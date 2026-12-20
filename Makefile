.DEFAULT_GOAL := check
.DELETE_ON_ERROR:

PROJECT := default.project.json
PLACE := build/the-meanest-kid.rbxlx
MAP := sourcemap.json
PORT ?= 34872
ROBLOX_TYPES ?=

.PHONY: check check-roblox versions format format-check lint types test build sourcemap sourcemap-watch build-check manifest deps registry-check serve

check: format-check lint types test manifest build-check

check-roblox: format-check test manifest build-check
	@test -n "$(ROBLOX_TYPES)" && test -r "$(ROBLOX_TYPES)" || { \
		printf '%s\n' 'Set ROBLOX_TYPES to a readable Roblox Luau definitions file.' >&2; exit 1; }
	selene --config selene.roblox.toml src
	selene tests
	luau-lsp analyze --platform=standard tests
	luau-lsp analyze --platform=roblox --sourcemap=$(MAP) --definitions:@roblox="$(ROBLOX_TYPES)" src

versions:
	@set -e; for tool in rokit rojo wally stylua selene lune luau-lsp git make python3; do \
		printf '\n%s\n' "$$tool"; "$$tool" --version; done

format:
	stylua src tests

format-check:
	stylua --check src tests

lint:
	selene src tests

types:
	luau-lsp analyze --platform=standard src tests

test:
	lune run tests/project_info

build:
	mkdir -p build
	rojo build $(PROJECT) --output $(PLACE)

sourcemap:
	rojo sourcemap $(PROJECT) --include-non-scripts --output $(MAP)

sourcemap-watch:
	rojo sourcemap $(PROJECT) --include-non-scripts --output $(MAP) --watch

build-check: build sourcemap
	python3 tests/rojo_layout.py "$(MAP)" "$(PLACE)"

manifest:
	wally manifest-to-json --project-path .

deps:
	wally install

registry-check:
	wally search --project-path . promise

serve:
	rojo serve $(PROJECT) --address 127.0.0.1 --port $(PORT)
