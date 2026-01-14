SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help
help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

.PHONY: clean
clean: ## remove files created during build pipeline
	$(call print-target)
	rm -rf dist
	rm -f coverage.*
	rm -f '"$(shell go env GOCACHE)/../golangci-lint"'
	go clean -i -cache -testcache -modcache -fuzzcache -x

.PHONY: mod
mod: ## go mod tidy
	$(call print-target)
	go mod tidy
	cd tools && go mod tidy

.PHONY: inst
inst: ## go install tools
	$(call print-target)
	cd tools && go install $(shell cd tools && go list -f '{{ join .Imports " " }}' -tags=tools)

.PHONY: gen
gen: ## go generate
	$(call print-target)
	go generate ./...

LDFLAGS="-X main.version=$(shell git describe --tags --always --dirty)"

.PHONY: build
build: ## Build binary for local platform using goreleaser
build:
	$(call print-target)
	goreleaser build --clean --single-target --snapshot

.PHONY: build-docker
build-docker: ## Build Docker image for local platform
build-docker:
	$(call print-target)
	docker build -t existing-single-inrepo-port-ingress-autodeploy-20260114134734:local .

.PHONY: build-docker-push
build-docker-push: ## Build multi-arch Docker image and push (requires IMAGE=<image:tag>)
build-docker-push:
	$(call print-target)
	@if [ -z "$(IMAGE)" ]; then echo "ERROR: IMAGE is required (e.g., make build-docker-push IMAGE=myrepo/myservice:v1.0.0)"; exit 1; fi
	docker buildx build --platform linux/amd64,linux/arm64 --push -t $(IMAGE) .

.PHONY: release
release: ## Build multi-arch binaries using goreleaser (no Docker)
release:
	$(call print-target)
	goreleaser release --clean --snapshot

.PHONY: lint
lint: ## golangci-lint
	$(call print-target)
	golangci-lint run

.PHONY: fix
fix: ## golangci-lint
	$(call print-target)
	golangci-lint run --fix

.PHONY: test
test: ## go test
	$(call print-target)
	go test -race -covermode=atomic -coverprofile=coverage.out -coverpkg=./... ./...
	go tool cover -html=coverage.out -o coverage.html


define print-target
    @printf "Executing target: \033[36m$@\033[0m\n"
endef
