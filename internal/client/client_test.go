package client

import (
	"context"
	"net/http"
	"net/http/httptest"
	"sync"
	"testing"
	"time"
)

// TestWritesToOneObjectAreSerialised guards against lost updates: NetBox saves
// the whole row on a PATCH, so two concurrent PATCHes to one device, such as
// its primary IPv4 and IPv6 attachments, can each undo the other's change.
func TestWritesToOneObjectAreSerialised(t *testing.T) {
	var mu sync.Mutex
	inFlight := map[string]int{}
	most := map[string]int{}
	track := func(key string, delta int) {
		mu.Lock()
		defer mu.Unlock()
		inFlight[key] += delta
		if inFlight[key] > most[key] {
			most[key] = inFlight[key]
		}
	}
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		for _, key := range []string{r.Method + " " + r.URL.Path, r.Method} {
			track(key, 1)
		}
		time.Sleep(20 * time.Millisecond)
		for _, key := range []string{r.Method + " " + r.URL.Path, r.Method} {
			track(key, -1)
		}
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"id": 1}`))
	}))
	defer srv.Close()

	c, err := New(Options{ServerURL: srv.URL, Token: "token"})
	if err != nil {
		t.Fatal(err)
	}
	ctx := context.Background()
	var wg sync.WaitGroup
	for range 4 {
		for _, req := range []struct{ method, path string }{
			{"PATCH", "dcim/devices/1/"},
			{"PATCH", "dcim/devices/2/"},
			{"GET", "dcim/devices/1/"},
		} {
			wg.Add(1)
			go func() {
				defer wg.Done()
				var body any
				if req.method == "PATCH" {
					body = map[string]any{"description": "x"}
				}
				if _, err := c.Do(ctx, req.method, req.path, nil, body); err != nil {
					t.Error(err)
				}
			}()
		}
	}
	wg.Wait()

	if n := most["PATCH /api/dcim/devices/1/"]; n != 1 {
		t.Errorf("%d PATCHes to one device overlapped, want 1 at a time", n)
	}
	if n := most["PATCH"]; n < 2 {
		t.Errorf("PATCHes to different devices never overlapped (%d at most); they should run in parallel", n)
	}
	if n := most["GET /api/dcim/devices/1/"]; n < 2 {
		t.Errorf("reads were serialised (%d at most); only writes should be", n)
	}
}

// TestServerErrorRetried checks a 500, which is how NetBox reports a broken
// deadlock, is retried for a write that can be sent again, and not for a
// POST, which may have created the object.
func TestServerErrorRetried(t *testing.T) {
	var mu sync.Mutex
	calls := map[string]int{}
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		mu.Lock()
		calls[r.Method]++
		n := calls[r.Method]
		mu.Unlock()
		if n == 1 {
			http.Error(w, "deadlock detected", http.StatusInternalServerError)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"id": 1}`))
	}))
	defer srv.Close()

	c, err := New(Options{ServerURL: srv.URL, Token: "token"})
	if err != nil {
		t.Fatal(err)
	}
	ctx := context.Background()
	if _, err := c.Do(ctx, "PATCH", "dcim/devices/1/", nil, map[string]any{"name": "d"}); err != nil {
		t.Errorf("PATCH after a 500: %v; want it retried", err)
	}
	if _, err := c.Do(ctx, "POST", "dcim/devices/", nil, map[string]any{"name": "d"}); StatusOf(err) != http.StatusInternalServerError {
		t.Errorf("POST after a 500: %v; want the 500, not a retry", err)
	}
	if calls["POST"] != 1 {
		t.Errorf("POST sent %d times, want once", calls["POST"])
	}
}
