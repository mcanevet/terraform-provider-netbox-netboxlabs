// Package client is a minimal NetBox REST client: JSON in (or multipart, for
// uploads), JSON out, with the error bodies NetBox returns kept intact so
// diagnostics can show them.
package client

import (
	"bytes"
	"context"
	"crypto/sha256"
	"crypto/tls"
	"crypto/x509"
	"encoding/json"
	"fmt"
	"io"
	"math/rand/v2"
	"mime/multipart"
	"net/http"
	"net/url"
	"sort"
	"strings"
	"sync"
	"time"
)

type Client struct {
	base      *url.URL
	token     string
	http      *http.Client
	userAgent string
	headers   map[string]string
	// writing holds a mutex per object path. NetBox saves the whole row on a
	// PATCH, so two concurrent writes to one object, such as a device's
	// primary IPv4 and IPv6 attachments, can each undo the other's change.
	writing sync.Map
}

type Options struct {
	ServerURL          string
	Token              string
	InsecureSkipVerify bool
	// CACertPEM is added to the system trust store, for a NetBox whose
	// certificate comes from a private CA.
	CACertPEM []byte
	Headers   map[string]string
	Timeout   time.Duration
	UserAgent string
}

func New(opts Options) (*Client, error) {
	base, err := url.Parse(strings.TrimRight(opts.ServerURL, "/") + "/")
	if err != nil || base.Scheme == "" || base.Host == "" {
		return nil, fmt.Errorf("server_url %q is not an absolute URL", opts.ServerURL)
	}
	transport, err := transportFor(opts.InsecureSkipVerify, opts.CACertPEM)
	if err != nil {
		return nil, err
	}
	timeout := opts.Timeout
	if timeout == 0 {
		timeout = 60 * time.Second
	}
	return &Client{
		base:      base,
		token:     opts.Token,
		http:      &http.Client{Transport: transport, Timeout: timeout},
		userAgent: opts.UserAgent,
		headers:   opts.Headers,
	}, nil
}

// Clients with the same TLS settings share a transport, so a process that
// configures the provider many times, as the acceptance tests do, reuses its
// connections instead of leaving each client's open and idle; NetBox's
// server can stop answering new ones until those time out.
var (
	transportsMu sync.Mutex
	transports   = map[string]*http.Transport{}
)

func transportFor(insecure bool, caPEM []byte) (*http.Transport, error) {
	key := fmt.Sprintf("%t/%x", insecure, sha256.Sum256(caPEM))
	transportsMu.Lock()
	defer transportsMu.Unlock()
	if t, ok := transports[key]; ok {
		return t, nil
	}
	transport := &http.Transport{Proxy: http.ProxyFromEnvironment}
	if base, ok := http.DefaultTransport.(*http.Transport); ok {
		transport = base.Clone()
	}
	tlsConfig := &tls.Config{InsecureSkipVerify: insecure} //nolint:gosec // practitioner opt-in
	if len(caPEM) > 0 {
		pool, err := x509.SystemCertPool()
		if err != nil || pool == nil {
			pool = x509.NewCertPool()
		}
		if !pool.AppendCertsFromPEM(caPEM) {
			return nil, fmt.Errorf("ca_cert_file contains no PEM certificates")
		}
		tlsConfig.RootCAs = pool
	}
	transport.TLSClientConfig = tlsConfig
	transports[key] = transport
	return transport, nil
}

// Error is a non-2xx response, with NetBox's body preserved.
type Error struct {
	Method string
	Path   string
	Status int
	Body   string
}

func (e *Error) Error() string {
	body := e.Body
	if len(body) > 2000 {
		body = body[:2000] + "…"
	}
	return fmt.Sprintf("%s %s: HTTP %d: %s", e.Method, e.Path, e.Status, body)
}

func IsNotFound(err error) bool {
	return StatusOf(err) == http.StatusNotFound
}

// StatusOf is the HTTP status of a NetBox error response, or 0 for any other
// error.
func StatusOf(err error) int {
	if e, ok := err.(*Error); ok {
		return e.Status
	}
	return 0
}

func (c *Client) authorization() string {
	// v2 tokens (NetBox 4.5+) are bearer tokens with an nbt_ prefix; v1 tokens
	// use NetBox's own Token scheme.
	if strings.HasPrefix(c.token, "nbt_") {
		return "Bearer " + c.token
	}
	return "Token " + c.token
}

// Do sends a request to an API path such as "dcim/sites/1/" and decodes the
// JSON response into a generic value. Numbers decode as json.Number.
func (c *Client) Do(ctx context.Context, method, path string, query url.Values, body any) (any, error) {
	var payload []byte
	contentType := ""
	if body != nil {
		var err error
		if payload, err = json.Marshal(body); err != nil {
			return nil, err
		}
		contentType = "application/json"
	}
	return c.send(ctx, method, path, query, payload, contentType)
}

// File is one upload in a multipart request.
type File struct {
	Field string
	Name  string
	Data  []byte
}

// DoMultipart sends form fields and files as multipart/form-data, which is
// the only way NetBox accepts a file.
func (c *Client) DoMultipart(ctx context.Context, method, path string, fields map[string]string, files []File) (any, error) {
	var buf bytes.Buffer
	w := multipart.NewWriter(&buf)
	names := make([]string, 0, len(fields))
	for name := range fields {
		names = append(names, name)
	}
	sort.Strings(names)
	for _, name := range names {
		if err := w.WriteField(name, fields[name]); err != nil {
			return nil, err
		}
	}
	for _, f := range files {
		part, err := w.CreateFormFile(f.Field, f.Name)
		if err != nil {
			return nil, err
		}
		if _, err := part.Write(f.Data); err != nil {
			return nil, err
		}
	}
	if err := w.Close(); err != nil {
		return nil, err
	}
	return c.send(ctx, method, path, nil, buf.Bytes(), w.FormDataContentType())
}

// lockWrites serialises writes to one object path, and leaves reads and
// creates, which touch no existing row, to run in parallel.
func (c *Client) lockWrites(method, path string) func() {
	switch method {
	case http.MethodPatch, http.MethodPut, http.MethodDelete:
	default:
		return func() {}
	}
	m, _ := c.writing.LoadOrStore(path, &sync.Mutex{})
	mu, ok := m.(*sync.Mutex)
	if !ok {
		return func() {}
	}
	mu.Lock()
	return mu.Unlock
}

func (c *Client) send(ctx context.Context, method, path string, query url.Values, payload []byte, contentType string) (any, error) {
	defer c.lockWrites(method, path)()
	ref := &url.URL{Path: "api/" + strings.TrimLeft(path, "/")}
	if len(query) > 0 {
		ref.RawQuery = query.Encode()
	}
	target := c.base.ResolveReference(ref)

	const attempts = 5
	var lastErr error
	for attempt := 0; attempt < attempts; attempt++ {
		if attempt > 0 {
			// Full jitter on an exponential base: parallel applies against one
			// NetBox otherwise retry in lockstep and collide again.
			backoff := time.Duration(250*(1<<attempt)) * time.Millisecond
			delay := time.Duration(rand.Int64N(int64(backoff)))
			select {
			case <-ctx.Done():
				return nil, ctx.Err()
			case <-time.After(delay):
			}
		}

		req, err := http.NewRequestWithContext(ctx, method, target.String(), bytes.NewReader(payload))
		if err != nil {
			return nil, err
		}
		for k, v := range c.headers {
			req.Header.Set(k, v)
		}
		req.Header.Set("Accept", "application/json")
		req.Header.Set("Authorization", c.authorization())
		if contentType != "" {
			req.Header.Set("Content-Type", contentType)
		}
		if c.userAgent != "" {
			req.Header.Set("User-Agent", c.userAgent)
		}

		resp, err := c.http.Do(req)
		if err != nil {
			// Same reasoning as retryable: a POST that timed out may have landed.
			if method == http.MethodPost {
				return nil, err
			}
			lastErr = err
			continue
		}
		data, err := io.ReadAll(resp.Body)
		resp.Body.Close()
		if err != nil {
			lastErr = err
			continue
		}

		if resp.StatusCode >= 200 && resp.StatusCode < 300 {
			if len(bytes.TrimSpace(data)) == 0 {
				return nil, nil
			}
			dec := json.NewDecoder(bytes.NewReader(data))
			dec.UseNumber()
			var out any
			if err := dec.Decode(&out); err != nil {
				return nil, fmt.Errorf("%s %s: decoding response: %w", method, path, err)
			}
			return out, nil
		}

		lastErr = &Error{Method: method, Path: path, Status: resp.StatusCode, Body: string(data)}
		if !retryable(method, resp.StatusCode) {
			return nil, lastErr
		}
	}
	return nil, lastErr
}

func retryable(method string, status int) bool {
	if status == http.StatusTooManyRequests {
		return true
	}
	// A gateway error after a POST may follow a create that succeeded, and a
	// retry would make a second object.
	if method == http.MethodPost {
		return false
	}
	switch status {
	// A 500 is what NetBox answers when Postgres breaks a deadlock between
	// two writes, such as a device update and a delete of one of its cables;
	// the losing transaction rolled back, so the request can be sent again.
	case http.StatusInternalServerError, http.StatusConflict, http.StatusBadGateway,
		http.StatusServiceUnavailable, http.StatusGatewayTimeout:
		return true
	}
	return false
}
