# The task runner for aaronsaray.com.
# Run "make" or "make help" for the target list.

SHELL := /bin/sh
.DEFAULT_GOAL := help

# The title reaches the script through the environment, never pasted
# into the shell command, so quotes and $ in it arrive as typed. make
# expands a command-line variable before exporting it, which would eat
# a $; $(value) takes it unexpanded, and override lets a makefile
# assignment beat the command line.
override TITLE := $(value TITLE)
export TITLE

# Positional arguments. When the first goal is a passthrough target, the words
# after it become ARGS: "make test-browser tests/feeds.spec.ts" runs playwright
# with ARGS=tests/feeds.spec.ts.
# In that mode the targets inside the "ifndef PASSTHRU" blocks are undefined
# and every extra word resolves to the no-op match-anything rule, so
# "make test-browser clean" never reaches the clean target. A name=value word,
# --flag=value after -- included, stays with make as a variable and never
# reaches the CLI, so one whose name is not in PASSTHRU_VARS stops the run.
# ARGS="..." replaces the positional words, so giving both stops the run.
# A word that names another passthrough target would run that target too, so
# it stops the run.
PASSTHRU_TARGETS := test-browser
PASSTHRU_VARS    := ARGS
PASSTHRU         := $(filter $(firstword $(MAKECMDGOALS)),$(PASSTHRU_TARGETS))

ifdef PASSTHRU
POSITIONAL := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
EATEN_FLAG := $(filter-out --,$(firstword $(MAKEFLAGS)))
# The name in front of = or := in each word of the command-line variables, then
# the first of those names that is a command-line variable and is not in
# PASSTHRU_VARS. The origin test skips the pieces of a value that contains spaces.
OVERRIDE_NAMES := $(foreach PASSTHRU_WORD,$(MAKEOVERRIDES),$(firstword $(subst =, ,$(subst :=,=,$(PASSTHRU_WORD)))))
EATEN_VAR      := $(firstword $(foreach PASSTHRU_WORD,$(filter-out $(PASSTHRU_VARS),$(OVERRIDE_NAMES)),$(if $(filter command,$(firstword $(origin $(PASSTHRU_WORD)))),$(PASSTHRU_WORD))))

ifeq ($(MAKELEVEL),0)
ifneq ($(POSITIONAL),)
ifeq ($(origin ARGS),command line)
$(error ARGS replaces the words after "$(PASSTHRU)", so "$(POSITIONAL)" would be dropped. Put every argument inside ARGS)
endif
ifneq ($(filter $(PASSTHRU_TARGETS),$(POSITIONAL)),)
$(error "$(firstword $(filter $(PASSTHRU_TARGETS),$(POSITIONAL)))" is a target of its own and would run too. Pass the arguments in ARGS: make $(PASSTHRU) ARGS="<arguments>")
endif
ifneq ($(EATEN_FLAG),)
ifeq ($(findstring =,$(EATEN_FLAG)),)
$(error make took "$(patsubst ---%,--%,-$(EATEN_FLAG))" as its own option. Pass every argument inside ARGS: make $(PASSTHRU) ARGS="<arguments>")
endif
endif
endif
ifneq ($(EATEN_VAR),)
$(error make took "$(EATEN_VAR)=$(value $(EATEN_VAR))" as a variable of its own. Pass it inside ARGS: make $(PASSTHRU) ARGS="<arguments>")
endif
endif

ARGS := $(POSITIONAL)

.PHONY: _force
_force:

%: _force
	@:
endif

# Stays below the passthrough block: above it, --no-print-directory is the
# first word of MAKEFLAGS and every call with positional words fails.
MAKEFLAGS += --no-print-directory

ifndef PASSTHRU

##@ Help

.PHONY: help
help: ## List the available targets
	@awk 'BEGIN {FS = ":.*## "} \
		/^##@ / { printf "\n%s\n", substr($$0, 5); next } \
		/^[a-zA-Z0-9_-]+:.*## / { printf "  %-18s %s\n", $$1, $$2 }' \
		$(MAKEFILE_LIST)

##@ Setup

.PHONY: install
install: ## Locked install, then the Chromium download
	vp install --frozen-lockfile
	vp exec playwright install chromium

# --only-shell fetches the headless shell alone. A test that sets
# `channel` or runs headed needs the full Chromium build. The shared
# libraries Chromium links against come from the GitHub runner image.
.PHONY: ci
ci: ## Fresh install, then verify (the GitHub verify job runs only this)
	vp install --frozen-lockfile
	vp exec playwright install --only-shell chromium
	@$(MAKE) verify

##@ Build and run

.PHONY: dev
dev: ## Dev server at http://localhost:4321 (does not return; for the developer, the agent never runs this)
	vp run dev

.PHONY: build
build: ## Static build to dist/ (warm cache)
	vp run build

.PHONY: preview
preview: build ## Build, then serve dist/ (does not return; for the developer, the agent never runs this)
	vp run preview

##@ Write

.PHONY: post
post: ## New draft post dated today: make post TITLE="My Post Title"
	node scripts/new-post.ts "$$TITLE"

##@ Print

.PHONY: card
card: ## business-card/front.pdf and back.pdf from business-card/index.html
	node business-card/build.ts

##@ Lint

.PHONY: analyze
analyze: ## Type checks (astro check)
	vp run check

.PHONY: lint
lint: lint-github lint-js lint-format lint-md ## All four linters, changing no files: zizmor, ESLint, Prettier check, markdownlint

.PHONY: lint-github
lint-github: ## zizmor audit of .github/ only (needs Docker running)
	docker compose --progress quiet -f .tools/compose.yaml run --rm zizmor --quiet .

.PHONY: lint-js
lint-js: ## ESLint only
	vp run lint:js

.PHONY: lint-format
lint-format: ## Prettier check only
	vp run lint:format

.PHONY: lint-md
lint-md: ## markdownlint only
	vp run lint:md

.PHONY: lint-fix
lint-fix: ## Fix what lint reports: ESLint --fix, Prettier write, markdownlint --fix
	vp run lint:js --fix
	vp run format
	vp run lint:md --fix

.PHONY: lint-fix-format
lint-fix-format: ## Prettier write only
	vp run format

##@ Test

# ARGS= keeps a command-line ARGS from narrowing the run inside verify.
.PHONY: test
test: ## Build, then every browser test against dist/
	@$(MAKE) test-browser ARGS=

endif

# Inside a passthrough run the build target is undefined, so the build
# runs as a sub-make, which starts with no positional goals.
# vp run hands every word after the script name to the tool, a "--"
# included, so the arguments follow the name directly.
.PHONY: test-browser
test-browser: ## Build, then the browser tests: make test-browser tests/feeds.spec.ts | make test-browser ARGS="--grep copy"
	@$(MAKE) build
	vp run test $(ARGS)

ifndef PASSTHRU

##@ Gate

# Astro keeps two content caches: astro build reads
# node_modules/.astro/data-store.json, astro dev reads
# .astro/data-store.json. The rest of .astro/ stays: tsconfig.json
# includes .astro/types.d.ts.
# -exec rather than -delete: -delete implies depth-first on BSD and GNU
# find, which disables -prune, and the sweep would walk node_modules.
.PHONY: clean
clean: ## Remove dist/, both Astro content caches, Playwright output, .DS_Store files
	rm -rf dist test-results
	rm -f node_modules/.astro/data-store.json .astro/data-store.json
	find . -name node_modules -prune -o -name .DS_Store -type f -exec rm -f {} +

# Prerequisites run left to right, and the first failure stops the run.
.PHONY: verify
verify: clean analyze lint test ## The gate, in order: clean, analyze, lint, test (which builds)

##@ Deploy

.PHONY: deploy
deploy: ## Upload dist/ to Cloudflare (the GitHub deploy job runs this on main)
	vp run deploy

endif
