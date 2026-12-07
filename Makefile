PYTHON ?= python3
BREW   ?= brew
MISE   ?= mise
MISE_SHIMS ?= $(HOME)/.local/share/mise/shims
RUBY_VERSION ?= $(shell command cat .ruby-version 2>/dev/null)

# mise shims win when present: they resolve the Ruby pinned in .ruby-version
# for this directory, regardless of how the user's PATH is wired, so make
# works right after `make bootstrap` without touching any shell config.
# Without mise both fall back to whatever PATH provides.
RUBY   ?= $(or $(wildcard $(MISE_SHIMS)/ruby),ruby)
BUNDLE ?= $(or $(wildcard $(MISE_SHIMS)/bundle),bundle)
HOST   ?= 127.0.0.1
PORT   ?= 4000
LIVERELOAD_PORT ?= 35729
NODE   ?= node
NPM    ?= npm

.PHONY: help bootstrap install serve serve-drafts build prod check check-toolchain lint lint-inline-scripts new publish publish-list publish-check test test-publish clean

help:
	@echo "make bootstrap          One-time machine setup: brew + mise + the Ruby pinned in .ruby-version"
	@echo "make install            Install gems and npm dependencies"
	@echo "make serve              Dev server with livereload; picks the first free port from \$$PORT/\$$LIVERELOAD_PORT"
	@echo "make serve-drafts       Dev server including _drafts/"
	@echo "make build              Build site to _site/"
	@echo "make prod               Build site with JEKYLL_ENV=production"
	@echo "make check              Production build + htmlproofer (internal links)"
	@echo "make check-toolchain    Verify Ruby and Bundler versions (prerequisite of install/serve/build)"
	@echo "make lint               Run all template lints"
	@echo "make lint-inline-scripts  Block '//' line comments inside inline <script> blocks"
	@echo "make new title=...      Create a new draft in _drafts/ (optional: slug=...)"
	@echo "make publish file=... slug=...  Publish draft to _posts/ with full pipeline"
	@echo "make publish-list       List all drafts in _drafts/"
	@echo "make publish-check file=... slug=...  Dry-run publish (no disk writes)"
	@echo "make test-publish       Run publish pipeline test suite"
	@echo "make test               Run all script tests"
	@echo "make clean              Remove _site/ and .jekyll-cache/"

# Runs first for every target that hands the Gemfile to Bundler.
check-toolchain:
	@$(RUBY) scripts/check-toolchain.rb "$(BUNDLE)"

# One-time machine setup: Homebrew, mise and the pinned Ruby. It runs before
# any toolchain exists, so it has no check-toolchain prerequisite and uses
# only the shell. The settings mirror the wiring documented in README.md;
# attestations are disabled because the sigstore trust root cannot be
# fetched from networks where this repo is developed.
bootstrap:
	@command -v $(BREW) > /dev/null 2>&1 || { echo "Homebrew is required: https://brew.sh"; exit 1; }
	@$(BREW) list --formula mise > /dev/null 2>&1 || $(BREW) install mise
	@$(MISE) settings set idiomatic_version_file_enable_tools ruby
	@$(MISE) settings set not_found_system_fallback false
	@$(MISE) settings set ruby.github_attestations false
	@$(MISE) install ruby@$(RUBY_VERSION)
	@$(MISE) use --global ruby@$(RUBY_VERSION)
	@case ":$$PATH:" in *":$(MISE_SHIMS):"*) ;; *) echo "hint: add $(MISE_SHIMS) to your PATH (see README.md)"; ;; esac
	@echo "bootstrap done: ruby $(RUBY_VERSION); next: make install"

install: check-toolchain
	$(BUNDLE) config set --local path vendor/bundle
	$(BUNDLE) install
	$(NPM) install
	@command -v $(NODE) >/dev/null 2>&1 && test -d node_modules/beautiful-mermaid \
		&& echo "mermaid prerender: ready" \
		|| echo "WARNING: node/npm or the mermaid renderer is missing; diagrams fall back to CDN runtime rendering"

serve: check-toolchain
	@WEB_PORT=$$($(PYTHON) scripts/pick-port.py $(PORT)); \
	LR_PORT=$$($(PYTHON) scripts/pick-port.py $(LIVERELOAD_PORT)); \
	echo "web: http://$(HOST):$$WEB_PORT  livereload: $$LR_PORT"; \
	$(BUNDLE) exec jekyll serve -l --livereload-port $$LR_PORT -H $(HOST) -P $$WEB_PORT

serve-drafts: check-toolchain
	@WEB_PORT=$$($(PYTHON) scripts/pick-port.py $(PORT)); \
	LR_PORT=$$($(PYTHON) scripts/pick-port.py $(LIVERELOAD_PORT)); \
	echo "web: http://$(HOST):$$WEB_PORT  livereload: $$LR_PORT"; \
	$(BUNDLE) exec jekyll serve -l --livereload-port $$LR_PORT --drafts -H $(HOST) -P $$WEB_PORT

build: check-toolchain
	$(BUNDLE) exec jekyll build

prod: check-toolchain
	JEKYLL_ENV=production $(BUNDLE) exec jekyll build

check: prod
	$(BUNDLE) exec htmlproofer _site \
	  --disable-external \
	  --allow-hash-href \
	  --ignore-urls "/^\/(posts|tags|categories|archives)\//"

lint: lint-inline-scripts

lint-inline-scripts:
	@$(PYTHON) scripts/lint-inline-scripts.py

new:
	@if [ -z "$(title)" ]; then \
	  echo "usage: make new title=\"Post Title\" [slug=my-slug]"; exit 1; \
	fi
	@scripts/new-post.sh "$(title)" $(slug)

publish:
	@if [ -z "$(file)" ] || [ -z "$(slug)" ]; then \
	  echo 'usage: make publish file="..." slug="..." [categories=...] [tags=...] [image=...] [description=...] [date=...] [src=...] [dry-run=1] [force=1]'; exit 1; \
	fi
	@$(PYTHON) scripts/publish.py \
	  --file "$(file)" --slug "$(slug)" \
	  $(if $(categories),--categories "$(categories)") \
	  $(if $(tags),--tags "$(tags)") \
	  $(if $(image),--image "$(image)") \
	  $(if $(description),--description "$(description)") \
	  $(if $(date),--date "$(date)") \
	  $(if $(src),--src "$(src)") \
	  $(if $(dry-run),--dry-run) \
	  $(if $(force),--force)

publish-list:
	@$(PYTHON) scripts/publish.py --list

publish-check:
	@if [ -z "$(file)" ] || [ -z "$(slug)" ]; then \
	  echo 'usage: make publish-check file="..." slug="..."'; exit 1; \
	fi
	@$(PYTHON) scripts/publish.py \
	  --file "$(file)" --slug "$(slug)" --dry-run \
	  $(if $(categories),--categories "$(categories)") \
	  $(if $(tags),--tags "$(tags)") \
	  $(if $(image),--image "$(image)") \
	  $(if $(description),--description "$(description)") \
	  $(if $(src),--src "$(src)")

test-publish:
	@$(PYTHON) -m pytest scripts/test_publish.py -v

test:
	@$(PYTHON) -m pytest scripts -v

clean:
	rm -rf _site .jekyll-cache
