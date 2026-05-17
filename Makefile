COMMIT := $(shell git rev-parse --short=8 HEAD 2>/dev/null || echo dev)
VERSION := $(or $(VERSION), $(shell git describe --tags --always 2>/dev/null || echo dev))
VENDOR_AUTOLOAD := vendor/autoload.php
SPEC := bmlt-semantic-openapi.json
PORT ?= 8765

ifeq ($(PROD)x, x)
	COMPOSER_ARGS := --prefer-dist --no-progress --no-interaction
else
	COMPOSER_ARGS := --no-dev --prefer-dist --no-progress --no-interaction --optimize-autoloader
endif

help:  ## Print the help documentation
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

$(VENDOR_AUTOLOAD):
	composer install $(COMPOSER_ARGS)

.PHONY: composer
composer: $(VENDOR_AUTOLOAD)  ## Runs composer install (PROD=1 for --no-dev)

.PHONY: generate
generate: $(VENDOR_AUTOLOAD)  ## Regenerate $(SPEC) from src/ PHP attributes
	@php bin/generate.php

.PHONY: lint
lint:  ## Lint the OpenAPI spec with @redocly/cli
	npx -y @redocly/cli@latest lint $(SPEC)

.PHONY: serve
serve:  ## Serve Swagger UI locally on $PORT (default 8765)
	python3 -m http.server $(PORT)

.PHONY: check
check: generate lint  ## Regenerate the spec and lint it

.PHONY: clean
clean:  ## Remove build artifacts
	rm -rf vendor composer.lock
