.PHONY: help status lint shellcheck markdownlint pycompile test clean all opencode-config results results-import
.PHONY: audit-bench-check
.PHONY: ollama-model-check ollama-install ollama-start ollama-pull
.PHONY: ollama-stop ollama-status ollama-logs ollama-bench ollama-capability
.PHONY: vllm-metal-model-check vllm-metal-install vllm-metal-pull
.PHONY: vllm-metal-start vllm-metal-stop vllm-metal-status vllm-metal-logs
.PHONY: vllm-metal-bench vllm-metal-capability
.PHONY: splash-model-check splash-install splash-pull splash-start splash-stop
.PHONY: splash-status splash-logs splash-bench splash-capability
.PHONY: lmstudio-model-check lmstudio-install lmstudio-pull lmstudio-start
.PHONY: lmstudio-stop lmstudio-status lmstudio-logs lmstudio-bench lmstudio-capability
.PHONY: ds4-model-check ds4-install ds4-pull ds4-start ds4-stop ds4-status ds4-logs
.PHONY: ds4-bench ds4-capability
.PHONY: kapitsa-model-check kapitsa-install kapitsa-pull kapitsa-start kapitsa-stop
.PHONY: kapitsa-status kapitsa-logs kapitsa-bench kapitsa-capability

# Every target here is phony, so GNU Make's built-in rules can only do harm.
# Left on, a mistyped target matches the built-in `%: %.sh` rule and silently
# writes an executable copy of a script instead of failing; `make stop` in
# vllm/ once produced a stale copy of stop.sh that stopped nothing. .DEFAULT
# then makes a mistyped target an error plus the target list.
MAKEFLAGS += --no-builtin-rules
.SUFFIXES:

.DEFAULT:
	@echo "error: unknown target '$@'" >&2; \
	echo >&2; \
	$(MAKE) --no-print-directory help >&2; \
	exit 1

# The AuditBench v4 and Capability Check v3 harnesses live in the sibling
# llm-audit-bench repository, with the results_record renderer. Bench,
# capability, test and results targets import them via PYTHONPATH.
AUDIT_BENCH_DIR ?= $(abspath ../llm-audit-bench)
AUDIT_BENCH_SRC := $(AUDIT_BENCH_DIR)/src

# No default model. Start, pull, and benchmark targets require MODEL to name a
# config in the runtime's models directory. A silent default once launched the
# wrong model in a way run.sh could not see, costing a full readiness timeout.
MODEL           ?=
# AuditBench v4 canonical settings. Override streams with 1,N per candidate
# N while locating a host's serving concurrency; publish the canonical run.
# Sampling is a model fact: each model config declares <PREFIX>_SAMPLING.
AUDIT_BENCH_STREAMS ?= 1,2,4,8
AUDIT_BENCH_PROFILE ?= session
AUDIT_BENCH_SAMPLES ?= 3
AUDIT_BENCH_TARGET_TOLERANCE ?= 0.02
AUDIT_BENCH_TIMEOUT ?= 7200
AUDIT_BENCH_DRY_RUN ?= 0
AUDIT_BENCH_ACTIVE_SLOTS ?=
AUDIT_BENCH_KV_TOKENS ?=
# Empty means the harness default state directory on the executing host.
AUDIT_BENCH_OUTPUT_DIR ?=
AUDIT_BENCH_REPO_COMMIT ?= $(shell git rev-parse --verify HEAD 2>/dev/null)
AUDIT_BENCH_REPO_DIRTY ?= $(shell if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then if test -z "$$(git status --porcelain)"; then echo 0; else echo 1; fi; else echo unknown; fi)
AUDIT_BENCH_VARS := AUDIT_BENCH_STREAMS AUDIT_BENCH_PROFILE \
	AUDIT_BENCH_SAMPLES AUDIT_BENCH_TARGET_TOLERANCE \
	AUDIT_BENCH_TIMEOUT AUDIT_BENCH_DRY_RUN AUDIT_BENCH_ACTIVE_SLOTS \
	AUDIT_BENCH_KV_TOKENS AUDIT_BENCH_OUTPUT_DIR \
	AUDIT_BENCH_REPO_COMMIT AUDIT_BENCH_REPO_DIRTY
AUDIT_BENCH_ENV = $(strip $(foreach v,$(AUDIT_BENCH_VARS),$(v)=$($(v))))

CAPABILITY_TIMEOUT ?= 600
CAPABILITY_REASONING_TOKENS ?= 2048
# Empty means the harness default state directory on the executing host.
CAPABILITY_OUTPUT_DIR ?=
# Empty means the harness default samples per fitness task; 0 skips fitness
# and vulnerability identification.
CAPABILITY_FITNESS_SAMPLES ?=
# Minutes after which no further sample starts. Empty means none.
CAPABILITY_TIME_LIMIT ?=
CAPABILITY_ENV = CAPABILITY_TIMEOUT=$(CAPABILITY_TIMEOUT) \
	CAPABILITY_REASONING_TOKENS=$(CAPABILITY_REASONING_TOKENS) \
	CAPABILITY_OUTPUT_DIR=$(CAPABILITY_OUTPUT_DIR) \
	CAPABILITY_FITNESS_SAMPLES=$(CAPABILITY_FITNESS_SAMPLES) \
	CAPABILITY_TIME_LIMIT=$(CAPABILITY_TIME_LIMIT)

# The hf CLI that pulls run through uv when the host has no hf of its own and
# the runtime has no venv to take one from (ds4, LM Studio).
HF_HUB_VERSION ?= 1.33.0
export HF_HUB_VERSION

# Host tools are the user's to provide. A recipe line $(call require,TOOLS)
# fails naming every one missing from PATH.
require = missing=; for t in $(1); do command -v $$t >/dev/null 2>&1 || missing="$$missing $$t"; done; \
	test -z "$$missing" || { echo "error: missing required tool(s):$$missing" >&2; exit 1; };

VLLM_METAL_DIR := vllm-metal
# vLLM-Metal runs on Apple Silicon only. The plugin paired with the prebuilt
# vLLM macOS arm64 wheel of the same version; the plugin wheel pins an exact
# mlx (ABI-locked), an mlx-lm git SHA and a Transformers range. Digests match
# the GitHub release assets and are verified by install.sh. The plugin loads
# the HF processor at startup, so confs pin processor-compatible revisions.
VLLM_METAL_VERSION ?= 0.31.0
VLLM_METAL_WHEEL_SHA256 ?= e2ab31296f8c42d8b65c8d5f5490f160087d1070178444870a5672e44aaacf6e
VLLM_METAL_VLLM_VERSION ?= 0.31.0
VLLM_METAL_VLLM_WHEEL_SHA256 ?= 21378516a51ff15029f71168e827b94660e21b39484eb52277166f01ac7dd686

SPLASH_DIR := splash
DS4_DIR := ds4
SPLASH_VERSION ?= 1.8.0
SPLASH_ARCHIVE_SHA256 ?= b7c16546f663a8ba40270951248db0ee7c72ec482f644fa574cac30e80a9255a
export SPLASH_VERSION SPLASH_ARCHIVE_SHA256
SPLASH_MODEL_CONF ?= $(SPLASH_DIR)/models/$(MODEL).conf

KAPITSA_DIR := kapitsa
# The release's darwin-arm64 archive, and its source commit (the tag's merge
# commit), which carries the model converters the archive leaves out.
KAPITSA_VERSION ?= 0.2.36
KAPITSA_ARCHIVE_SHA256 ?= c88e9eecad73dab17aa300aa6dfab4a4a3370bc06b8f44e04a3e6928c482d1b3
KAPITSA_SOURCE_COMMIT ?= fe6a17af95a58085dcea40f06764b893c2c58ec8
export KAPITSA_VERSION KAPITSA_ARCHIVE_SHA256 KAPITSA_SOURCE_COMMIT
KAPITSA_MODEL_CONF ?= $(KAPITSA_DIR)/models/$(MODEL).conf

LMSTUDIO_DIR := lmstudio
# The operator installs and updates the desktop app and its engines, so the pins
# name the release measured here: bench and capability refuse any other, while
# install and start report the drift and serve it.
LMSTUDIO_VERSION ?= 0.4.25+1
LMSTUDIO_SPLASH_ENGINE_VERSION ?= 1.3.0
LMSTUDIO_MLX_ENGINE_VERSION ?= 1.14.0
export LMSTUDIO_VERSION LMSTUDIO_SPLASH_ENGINE_VERSION LMSTUDIO_MLX_ENGINE_VERSION

OLLAMA_DIR := ollama
# Managed Ollama runtimes, all reviewed releases with the digest of the
# universal ollama-darwin.tgz from the release's sha256sum.txt; ollama-install
# refuses an unverified archive.
# Default 0.40.19, for every profile: llama.cpp b12734,
# past the Metal mul_mat_id fix for nine-expert MoE layers and the first
# whose Metal backend runs NVFP4 matmuls. The M5's MLX
# profiles passed the post-prefill commit memory runaway retest on 0.40.6
# (2026-10-17: three cache-busted deep prefills under a watchdog), which
# 0.33.2, 0.33.3 and 0.34.2 failed; all four passed it again on 0.40.8
# (2026-10-23, ollama/BENCHMARKS.md). 0.40.x keeps a second model index,
# manifests-v2/; 0.40.1's local compat migration rewrote older GGUF tags
# there, which 0.40.3 and later no longer do on load (ollama/AGENTS.md).
OLLAMA_VERSION ?= 0.40.19
OLLAMA_ARCHIVE_SHA256_DARWIN ?= c335802128e9ac33fc0599fa9da661c3d44fbe0dc0176bb6a2f4134386205942
# Expected active runner slots; must match the OLLAMA_NUM_PARALLEL used at start.
OLLAMA_BENCH_JOBS ?= 1
OLLAMA_BENCH_LOAD_ONLY ?= 0
# The model names a runtime directory's configs provide.
models = $(patsubst $(1)/models/%.conf,%,$(wildcard $(1)/models/*.conf))
# Print names wrapped and indented below a runtime's line; any second
# argument nests them two columns deeper, under a sub-heading.
print_names = echo "$(1)" | fold -s -w $(if $(2),110,112) | sed -e 's/ *$$//' -e 's/^/        $(if $(2),  )/'
print_models = $(call print_names,$(call models,$(1)))
# Ollama serves MLX (safetensors) configs through its MLX runner, the rest as GGUF.
ollama_mlx = $(patsubst $(OLLAMA_DIR)/models/%.conf,%,$(shell grep -l 'OLLAMA_EXPECTED_FORMAT:-safetensors' $(OLLAMA_DIR)/models/*.conf))

help:
	@echo "llm-local-servers - Managed local inference serving fleet"
	@echo ""
	@echo "  make status      - Show every server's status"
	@echo "  make lint        - Run all linters (shellcheck + markdownlint + pycompile)"
	@echo "  make test        - Run the unit tests (needs the llm-audit-bench checkout)"
	@echo "  make opencode-config - Regenerate opencode/*/opencode.json from the model configs"
	@echo "  make results-import HARDWARE=<slug> FILE=<json> - Import a retained result into docs/hardware"
	@echo "  make results     - Re-render the docs/hardware page tables from their records"
	@echo "  make all         - Run lint and test"
	@echo "  make clean       - Remove Python bytecode and editor droppings"
	@echo ""
	@echo "  AuditBench v4 and Capability Check v3 run from the sibling"
	@echo "  llm-audit-bench checkout: AUDIT_BENCH_DIR=$(AUDIT_BENCH_DIR)"
	@echo ""
	@echo "  Usage: make <runtime>-<verb> [MODEL=<name>]"
	@echo "  MODEL is required by pull, start, bench and capability."
	@echo ""
	@echo "  Verbs:"
	@echo "    install     Install or check the pinned runtime"
	@echo "    pull        Download and verify the model's pinned revision"
	@echo "    start       Start the server detached and load the model"
	@echo "    status      Show process, identity, context and memory"
	@echo "    logs        Follow the server log"
	@echo "    bench       Run AuditBench v4"
	@echo "    capability  Check engine and model compatibility, score audit aptitude"
	@echo "    stop        Stop and verify the GPU, memory and port were released"
	@echo ""
	@echo "  Runtimes and models:"
	@echo "    ollama      Ollama, port 11434; pull goes through the running server"
	@echo "        GGUF:"
	@$(call print_names,$(filter-out $(ollama_mlx),$(call models,$(OLLAMA_DIR))),1)
	@echo "        MLX:"
	@$(call print_names,$(ollama_mlx),1)
	@echo ""
	@echo "    vllm-metal  vLLM-Metal on Apple Silicon, port 8021"
	@$(call print_models,$(VLLM_METAL_DIR))
	@echo ""
	@echo "    splash      Splash on Apple Silicon M3+, port 8022"
	@$(call print_models,$(SPLASH_DIR))
	@echo ""
	@echo "    ds4         ds4 (DwarfStar) on Apple Silicon, port 8023; interactive use only"
	@$(call print_models,$(DS4_DIR))
	@echo ""
	@echo "    kapitsa     Kapitsa on Apple Silicon, port 8024; pull converts what needs it"
	@$(call print_models,$(KAPITSA_DIR))
	@echo ""
	@echo "    lmstudio    LM Studio, port 1234; install checks the user-installed app and engines"
	@$(call print_models,$(LMSTUDIO_DIR))
	@echo ""

# Every local runtime's server and model lines, one after another; a failing
# one does not hide the rest, but fails the target.
status:
	@rc=0; for r in vllm-metal splash lmstudio ollama ds4 kapitsa; do \
		echo "== $$r"; out="$$($(MAKE) --no-print-directory $$r-status)" || rc=1; \
		printf '%s\n' "$$out" | grep -E '^(server|model): '; \
	done; exit $$rc

# --- llm-audit-bench checkout guard ---

audit-bench-check:
	@test -f "$(AUDIT_BENCH_SRC)/audit_bench.py" \
		-a -f "$(AUDIT_BENCH_SRC)/capability_check.py" \
		-a -f "$(AUDIT_BENCH_SRC)/results_record.py" || { \
		echo "error: llm-audit-bench checkout not found at $(AUDIT_BENCH_DIR)" >&2; \
		echo "clone https://github.com/tuminoid/llm-audit-bench beside this repo," >&2; \
		echo "or point AUDIT_BENCH_DIR=<path> at an existing checkout" >&2; \
		exit 1; }

# --- Linting ---

SHELLCHECK_STRICT := -s bash -S style -o all -e SC2310,SC2311,SC2312
SHELL_SOURCES = $(shell find . -name '*.sh' -type f -not -path './.git/*' -not -path './.venv/*' -not -path './node_modules/*' | sort)

lint: shellcheck markdownlint pycompile

shellcheck:
	@$(call require,shellcheck)
	shellcheck $(SHELLCHECK_STRICT) $(SHELL_SOURCES)

markdownlint:
	@$(call require,markdownlint-cli2)
	markdownlint-cli2

pycompile:
	@$(call require,python3)
	@python3 -m compileall -q $(OLLAMA_DIR) $(VLLM_METAL_DIR) $(SPLASH_DIR) \
		$(LMSTUDIO_DIR) $(KAPITSA_DIR) $(DS4_DIR) opencode tests

# --- Test ---

test: audit-bench-check
	@$(call require,python3)
	@PYTHONPATH="$(AUDIT_BENCH_SRC)" python3 -m unittest discover -s tests -p 'test_*.py'

# --- opencode ---

# opencode/*/opencode.json are committed and generated; make test fails when stale.
opencode-config: audit-bench-check
	@$(call require,python3)
	@PYTHONPATH="$(AUDIT_BENCH_SRC)" python3 ./opencode/generate.py

# --- Results ---

# docs/hardware/<slug>.json holds each hardware's results, imported from the
# harness row projection of retained JSON by llm-audit-bench's results_record;
# the page tables are rendered from it, and make test fails when they are
# stale. An import may name only a profile with a model config.
PROFILES := $(patsubst %.conf,%,$(subst /models/,/,$(wildcard */models/*.conf)))

results-import: audit-bench-check
	@$(call require,python3)
	@test -n "$(HARDWARE)" && test -n "$(FILE)" || { \
		echo "error: set HARDWARE=<docs/hardware page slug> FILE=<retained JSON>" >&2; \
		exit 1; }
	@PYTHONPATH="$(AUDIT_BENCH_SRC)" python3 -m results_record import docs/hardware \
		"$(HARDWARE)" "$(FILE)" $(PROFILES)

results: audit-bench-check
	@$(call require,python3)
	@PYTHONPATH="$(AUDIT_BENCH_SRC)" python3 -m results_record render docs/hardware

# --- Clean ---

clean:
	@find . -type d -name '__pycache__' -not -path './.git/*' -exec rm -rf {} + 2>/dev/null || true
	@find . -type f \( -name '*~' -o -name '*.tmp' \) -not -path './.git/*' -delete 2>/dev/null || true

# --- Local Ollama ---

# Ollama is installed under the user's data directory rather than replacing
# /usr/local/bin/ollama. The latter is root-owned on some hosts, and using a
# versioned runtime also keeps this path independent of systemd.
ollama-model-check:
	@test -n "$(MODEL)" || { \
		echo "error: set MODEL=<name>" >&2; \
		echo "available:" >&2; \
		echo "  $(patsubst $(OLLAMA_DIR)/models/%.conf,%,$(wildcard $(OLLAMA_DIR)/models/*.conf))" >&2; \
		exit 1; }
	@test -f "$(OLLAMA_DIR)/models/$(MODEL).conf" || { \
		echo "error: no such Ollama model config: $(MODEL)" >&2; \
		echo "MODEL names models/<name>.conf, not the Ollama registry tag" >&2; \
		echo "available:" >&2; \
		echo "  $(patsubst $(OLLAMA_DIR)/models/%.conf,%,$(wildcard $(OLLAMA_DIR)/models/*.conf))" >&2; \
		exit 1; }

ollama-install:
	@$(call require,curl tar)
	@OLLAMA_VERSION=$(OLLAMA_VERSION) \
		OLLAMA_ARCHIVE_SHA256_DARWIN=$(OLLAMA_ARCHIVE_SHA256_DARWIN) \
		./$(OLLAMA_DIR)/install.sh

ollama-start: ollama-model-check
	@$(call require,curl)
	@OLLAMA_VERSION=$(OLLAMA_VERSION) ./$(OLLAMA_DIR)/run.sh $(MODEL)

ollama-pull: ollama-model-check
	@$(call require,curl)
	@OLLAMA_VERSION=$(OLLAMA_VERSION) ./$(OLLAMA_DIR)/pull.sh $(MODEL)

ollama-stop:
	@OLLAMA_VERSION=$(OLLAMA_VERSION) ./$(OLLAMA_DIR)/stop.sh

ollama-status:
	@$(call require,curl python3)
	@OLLAMA_VERSION=$(OLLAMA_VERSION) ./$(OLLAMA_DIR)/status.sh

ollama-logs:
	@tail -f "$${XDG_STATE_HOME:-$${HOME}/.local/state}/ollama/server.log"

ollama-bench: ollama-model-check audit-bench-check
	@$(call require,python3)
	@OLLAMA_VERSION=$(OLLAMA_VERSION) \
		OLLAMA_BENCH_JOBS=$(OLLAMA_BENCH_JOBS) \
		OLLAMA_BENCH_LOAD_ONLY=$(OLLAMA_BENCH_LOAD_ONLY) \
		$(AUDIT_BENCH_ENV) \
		PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		./$(OLLAMA_DIR)/bench.py $(MODEL)

ollama-capability: ollama-model-check audit-bench-check
	@$(call require,python3)
	@$(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		python3 ./$(OLLAMA_DIR)/capability.py $(MODEL)

# --- vLLM-Metal (Apple Silicon) ---
#
# The official vLLM plugin serving MLX-format models on Metal, loopback port
# 8021. Pinned release; see vllm-metal/AGENTS.md.
vllm-metal-model-check:
	@test -n "$(MODEL)" || { \
		echo "error: set MODEL=<name>" >&2; \
		echo "available:" >&2; \
		echo "  $(patsubst $(VLLM_METAL_DIR)/models/%.conf,%,$(wildcard $(VLLM_METAL_DIR)/models/*.conf))" >&2; \
		exit 1; }
	@test -f "$(VLLM_METAL_DIR)/models/$(MODEL).conf" || { \
		echo "error: no such vLLM-Metal model config: $(MODEL)" >&2; \
		echo "MODEL names models/<name>.conf, not the served model ID" >&2; \
		echo "available:" >&2; \
		echo "  $(patsubst $(VLLM_METAL_DIR)/models/%.conf,%,$(wildcard $(VLLM_METAL_DIR)/models/*.conf))" >&2; \
		exit 1; }

vllm-metal-install:
	@$(call require,curl)
	@VLLM_METAL_VERSION=$(VLLM_METAL_VERSION) \
		VLLM_METAL_WHEEL_SHA256=$(VLLM_METAL_WHEEL_SHA256) \
		VLLM_METAL_VLLM_VERSION=$(VLLM_METAL_VLLM_VERSION) \
		VLLM_METAL_VLLM_WHEEL_SHA256=$(VLLM_METAL_VLLM_WHEEL_SHA256) \
		./$(VLLM_METAL_DIR)/install.sh

vllm-metal-pull: vllm-metal-model-check
	@./$(VLLM_METAL_DIR)/pull.sh $(MODEL)

vllm-metal-start: vllm-metal-model-check
	@VLLM_METAL_VERSION=$(VLLM_METAL_VERSION) \
		VLLM_METAL_VLLM_VERSION=$(VLLM_METAL_VLLM_VERSION) \
		./$(VLLM_METAL_DIR)/run.sh $(MODEL)

vllm-metal-stop:
	@./$(VLLM_METAL_DIR)/stop.sh

vllm-metal-status:
	@$(call require,curl python3)
	@./$(VLLM_METAL_DIR)/status.sh

vllm-metal-logs:
	@tail -f "$${XDG_STATE_HOME:-$${HOME}/.local/state}/vllm-metal/server.log"

vllm-metal-bench: vllm-metal-model-check audit-bench-check
	@$(call require,python3)
	@VLLM_METAL_VERSION=$(VLLM_METAL_VERSION) \
		VLLM_METAL_VLLM_VERSION=$(VLLM_METAL_VLLM_VERSION) \
		$(AUDIT_BENCH_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		./$(VLLM_METAL_DIR)/bench.py $(MODEL)

vllm-metal-capability: vllm-metal-model-check audit-bench-check
	@$(call require,python3)
	@$(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		python3 ./$(VLLM_METAL_DIR)/capability.py $(MODEL)

# --- Splash (Apple Silicon M3+) ---

splash-model-check:
	@test -n "$(MODEL)" -a -f "$(SPLASH_MODEL_CONF)" || { \
		echo "error: set MODEL to a Splash config name:" >&2; \
		echo "  $(patsubst $(SPLASH_DIR)/models/%.conf,%,$(wildcard $(SPLASH_DIR)/models/*.conf))" >&2; \
		exit 1; }

splash-install:
	@$(call require,uv tar)
	@./$(SPLASH_DIR)/install.sh

splash-pull: splash-model-check
	@$(call require,uv)
	@SPLASH_MODEL_CONF="$(SPLASH_MODEL_CONF)" ./$(SPLASH_DIR)/pull.sh $(MODEL)

splash-start: splash-model-check
	@$(call require,uv)
	@SPLASH_MODEL_CONF="$(SPLASH_MODEL_CONF)" ./$(SPLASH_DIR)/run.sh $(MODEL)

splash-stop:
	@$(call require,uv)
	@./$(SPLASH_DIR)/stop.sh

splash-status:
	@$(call require,uv)
	@./$(SPLASH_DIR)/status.sh

splash-logs:
	@tail -f "$${SPLASH_STATE_DIR:-$${XDG_STATE_HOME:-$${HOME}/.local/state}/splash}/server.log"

splash-bench: splash-model-check audit-bench-check
	@$(call require,uv)
	@SPLASH_MODEL_CONF="$(SPLASH_MODEL_CONF)" $(AUDIT_BENCH_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		bash -c 'source splash/lib.sh; exec uv run --no-project --python "$${SPLASH_RUNTIME}/python/bin/python3" splash/bench.py "$$1"' bash $(MODEL)

splash-capability: splash-model-check audit-bench-check
	@$(call require,uv)
	@SPLASH_MODEL_CONF="$(SPLASH_MODEL_CONF)" $(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		bash -c 'source splash/lib.sh; exec uv run --no-project --python "$${SPLASH_RUNTIME}/python/bin/python3" splash/capability.py "$$1"' bash $(MODEL)

# --- Kapitsa (Apple Silicon) ---

kapitsa-model-check:
	@test -n "$(MODEL)" -a -f "$(KAPITSA_MODEL_CONF)" || { \
		echo "error: set MODEL to a Kapitsa config name:" >&2; \
		echo "  $(patsubst $(KAPITSA_DIR)/models/%.conf,%,$(wildcard $(KAPITSA_DIR)/models/*.conf))" >&2; \
		exit 1; }

kapitsa-install:
	@$(call require,uv tar git)
	@./$(KAPITSA_DIR)/install.sh

kapitsa-pull: kapitsa-model-check
	@$(call require,uv)
	@KAPITSA_MODEL_CONF="$(KAPITSA_MODEL_CONF)" ./$(KAPITSA_DIR)/pull.sh $(MODEL)

kapitsa-start: kapitsa-model-check
	@$(call require,uv)
	@KAPITSA_MODEL_CONF="$(KAPITSA_MODEL_CONF)" ./$(KAPITSA_DIR)/run.sh $(MODEL)

kapitsa-stop:
	@$(call require,uv)
	@./$(KAPITSA_DIR)/stop.sh

kapitsa-status:
	@$(call require,uv)
	@./$(KAPITSA_DIR)/status.sh

kapitsa-logs:
	@tail -f "$${KAPITSA_STATE_DIR:-$${XDG_STATE_HOME:-$${HOME}/.local/state}/kapitsa}/server.log"

kapitsa-bench: kapitsa-model-check audit-bench-check
	@$(call require,uv)
	@KAPITSA_MODEL_CONF="$(KAPITSA_MODEL_CONF)" $(AUDIT_BENCH_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		bash -c 'source kapitsa/lib.sh; exec uv run --no-project --python 3.12 kapitsa/bench.py "$$1"' bash $(MODEL)

kapitsa-capability: kapitsa-model-check audit-bench-check
	@$(call require,uv)
	@KAPITSA_MODEL_CONF="$(KAPITSA_MODEL_CONF)" $(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		bash -c 'source kapitsa/lib.sh; exec uv run --no-project --python 3.12 kapitsa/capability.py "$$1"' bash $(MODEL)

# --- ds4 (DwarfStar, Apple Silicon) ---

ds4-model-check:
	@test -n "$(MODEL)" -a -f "$(DS4_DIR)/models/$(MODEL).conf" || { \
		echo "error: set MODEL to a ds4 config name:" >&2; \
		echo "  $(patsubst $(DS4_DIR)/models/%.conf,%,$(wildcard $(DS4_DIR)/models/*.conf))" >&2; \
		exit 1; }

ds4-install:
	@$(call require,git cc)
	@./$(DS4_DIR)/install.sh

ds4-pull: ds4-model-check
	@./$(DS4_DIR)/pull.sh $(MODEL)

ds4-start: ds4-model-check
	@$(call require,git lsof curl)
	@./$(DS4_DIR)/run.sh $(MODEL)

ds4-stop:
	@./$(DS4_DIR)/stop.sh

ds4-status:
	@$(call require,curl python3)
	@./$(DS4_DIR)/status.sh

ds4-logs:
	@tail -f "$${DS4_STATE_DIR:-$${XDG_STATE_HOME:-$${HOME}/.local/state}/ds4}/server.log"

ds4-bench: ds4-model-check audit-bench-check
	@$(call require,python3)
	@$(AUDIT_BENCH_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" python3 ./$(DS4_DIR)/bench.py $(MODEL)

ds4-capability: ds4-model-check audit-bench-check
	@$(call require,python3)
	@$(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" python3 ./$(DS4_DIR)/capability.py $(MODEL)

# --- LM Studio ---

lmstudio-model-check:
	@test -n "$(MODEL)" -a -f "$(LMSTUDIO_DIR)/models/$(MODEL).conf" || { \
		echo "error: set MODEL to an LM Studio config name:" >&2; \
		echo "  $(patsubst $(LMSTUDIO_DIR)/models/%.conf,%,$(wildcard $(LMSTUDIO_DIR)/models/*.conf))" >&2; \
		exit 1; }

lmstudio-install:
	@$(call require,python3)
	@python3 ./$(LMSTUDIO_DIR)/runtime.py install

lmstudio-pull: lmstudio-model-check
	@$(call require,python3)
	@python3 ./$(LMSTUDIO_DIR)/runtime.py pull $(MODEL)

lmstudio-start: lmstudio-model-check
	@$(call require,python3)
	@python3 ./$(LMSTUDIO_DIR)/runtime.py start $(MODEL)

lmstudio-stop:
	@$(call require,python3)
	@python3 ./$(LMSTUDIO_DIR)/runtime.py stop

lmstudio-status:
	@$(call require,python3)
	@python3 ./$(LMSTUDIO_DIR)/runtime.py status

lmstudio-logs:
	@tail -f "$${LMSTUDIO_STATE_DIR:-$${XDG_STATE_HOME:-$${HOME}/.local/state}/lmstudio}/server.log"

lmstudio-bench: lmstudio-model-check audit-bench-check
	@$(call require,python3)
	@$(AUDIT_BENCH_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" python3 ./$(LMSTUDIO_DIR)/bench.py $(MODEL)

lmstudio-capability: lmstudio-model-check audit-bench-check
	@$(call require,python3)
	@$(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" python3 ./$(LMSTUDIO_DIR)/capability.py $(MODEL)

# --- All ---

all: lint test
