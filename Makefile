.PHONY: check generate lint generate-check breaking build vulncheck license-check secrets-check

# `go run` fetches each tool at its pinned version: nothing to install but Go.
BUF         := go run github.com/bufbuild/buf/cmd/buf@v1.76.0
GOVULNCHECK := go run golang.org/x/vuln/cmd/govulncheck@v1.10.0
GO_LICENSES := go run github.com/google/go-licenses@v1.6.0
GITLEAKS    := go run github.com/zricethezav/gitleaks/v8@v8.30.1

check: lint generate-check breaking build vulncheck license-check secrets-check
	@echo "All checks passed"

generate:
	$(BUF) format -w
	$(BUF) generate

lint:
	$(BUF) lint
	$(BUF) format -d --exit-code

# The committed Go code is what the .proto generates.
generate-check:
	$(BUF) generate
	@test -z "$$(git status --porcelain -- '*.pb.go')" || { \
		git --no-pager diff --stat -- '*.pb.go'; \
		echo "The generated Go code does not match the .proto: run 'make generate' and commit the result"; \
		exit 1; }

# Compares with the last version released before the change: the uncommitted one
# if there is one, else the last commit, so that a tagged commit is checked
# against its predecessor and not against itself. Only the first commit has no
# version to compare with: anywhere else the tags are missing from the clone.
breaking:
	@if [ -z "$$(git status --porcelain -- proto)" ]; then from=HEAD^; else from=HEAD; fi; \
	base=$$(git describe --tags --abbrev=0 --match 'v*' $$from 2>/dev/null); \
	if [ -z "$$base" ]; then \
		if [ "$$(git rev-parse --is-shallow-repository)" = false ] && [ "$$(git rev-list --count HEAD)" = 1 ]; then \
			echo "First version: nothing to compare with"; exit 0; fi; \
		echo "No released version found to compare with: run 'git fetch --tags --unshallow' or 'git fetch --tags'"; exit 1; fi; \
	echo "Checking compatibility with $$base"; \
	$(BUF) breaking --against ".git#tag=$$base"

build:
	go build ./...
	go vet ./...

vulncheck:
	$(GOVULNCHECK) ./...

license-check:
	$(GO_LICENSES) check ./... \
		--allowed_licenses=Apache-2.0,BSD-2-Clause,BSD-3-Clause,MIT,ISC \
		--ignore=github.com/hexcovery/api

# The whole history: in a public repository a secret removed by a later commit
# is still published.
secrets-check:
	$(GITLEAKS) git . --no-banner --redact
