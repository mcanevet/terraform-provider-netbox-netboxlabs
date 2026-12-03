SERIES ?= 4.6,4.7
PYTHON ?= .venv/bin/python

# Machine-specific settings, such as NETBOX_DATA_MODELS, kept out of git.
-include local.mk

default: build

# Recompile the model from NetBox's data models, read from the directory in
# NETBOX_DATA_MODELS (needs a venv with pyyaml). The full model is written to
# build/ir.json, which is not committed. The values the provider reads are
# written to internal/ir/models_gen.go, which is. CI does not run this.
ir:
	$(PYTHON) tooling/compile_ir.py --series $(SERIES) --out build/ir.json

# Re-record the acceptance fixtures against the NetBox from netbox-up (needs
# NETBOX_FIXTURE_FACTORY and NETBOX_DATA_MODELS).
fixtures:
	$(PYTHON) tooling/fixtures.py

build:
	go build -v ./...

install: build
	go install -v ./...

lint:
	golangci-lint run

fmt:
	gofmt -s -w -e .

test:
	go test -v -cover -timeout=120s -parallel=10 ./...

# Acceptance tests against a real NetBox. `make netbox-up` starts one.
testacc:
	set -a; . testing/.env; set +a; TF_ACC=1 go test -v -cover -timeout 120m ./...

netbox-up:
	testing/netbox.sh up $(NETBOX_VERSION)

netbox-down:
	testing/netbox.sh down

.PHONY: default ir fixtures build install lint fmt test testacc netbox-up netbox-down
