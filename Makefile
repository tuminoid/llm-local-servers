.PHONY: help status lint shellcheck markdownlint pycompile test clean all opencode-config results results-import
.PHONY: audit-bench-check
.PHONY: ollama-model-check ollama-install ollama-start ollama-pull
.PHONY: ollama-stop ollama-status ollama-logs ollama-bench ollama-capability
.PHONY: ollama-remote-deploy ollama-remote-harness ollama-remote-check ollama-remote-stopped-check
.PHONY: ollama-remote-bootstrap ollama-remote-start ollama-remote-pull
.PHONY: ollama-remote-stop ollama-remote-status ollama-remote-logs
.PHONY: ollama-remote-bench ollama-remote-capability ollama-remote-tunnel
.PHONY: vllm-model-check vllm-install vllm-pull vllm-start vllm-stop vllm-status vllm-logs
.PHONY: vllm-bench vllm-capability
.PHONY: vllm-remote-deploy vllm-remote-harness vllm-remote-check vllm-remote-bootstrap
.PHONY: vllm-remote-pull vllm-remote-start
.PHONY: vllm-remote-stop vllm-remote-status vllm-remote-logs vllm-remote-bench vllm-remote-capability
.PHONY: vllm-remote-tunnel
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
.PHONY: strata-model-check strata-install strata-pull strata-start strata-stop
.PHONY: strata-status strata-logs strata-bench strata-capability
.PHONY: strata-remote-check strata-remote-deploy strata-remote-harness strata-remote-bootstrap
.PHONY: strata-remote-pull strata-remote-start strata-remote-stop strata-remote-status
.PHONY: strata-remote-logs strata-remote-bench strata-remote-capability strata-remote-tunnel
.PHONY: freetoken-model-check freetoken-install freetoken-pull freetoken-start freetoken-stop
.PHONY: freetoken-status freetoken-logs freetoken-bench freetoken-capability
.PHONY: freetoken-remote-check freetoken-remote-deploy freetoken-remote-harness freetoken-remote-bootstrap
.PHONY: freetoken-remote-pull freetoken-remote-start freetoken-remote-stop freetoken-remote-status
.PHONY: freetoken-remote-logs freetoken-remote-bench freetoken-remote-capability freetoken-remote-tunnel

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

# The AuditBench v3 and Capability Check v3 harnesses live in the sibling
# llm-audit-bench repository, with the results_record renderer. Local bench,
# capability, test and results targets import them via PYTHONPATH; deploy
# targets rsync the two harness modules next to the adapters on remote hosts,
# where they import as adjacent files.
AUDIT_BENCH_DIR ?= $(abspath ../llm-audit-bench)
AUDIT_BENCH_SRC := $(AUDIT_BENCH_DIR)/src

VLLM_DIR := vllm
# No default model. Ollama and vLLM start, pull, and benchmark targets require
# MODEL to name a config in that server's models directory. A silent default
# launched the wrong vLLM model remotely in a way run.sh could not see, costing
# a full readiness timeout before it gave up.
MODEL           ?=
# vLLM 0.34.0 (Model Runner V2 only). Transformers 5.22.2: vLLM 0.34.0 needs
# >= 5.16.1 and < 5.23. ninja is a runtime dependency: the DFlash draft head
# is torch.compiled at engine init and inductor shells out to it.
# Each docs/hardware/ page names the pin its rows ran on.
VLLM_VERSION    ?= 0.34.0
VLLM_TRANSFORMERS_VERSION ?= 5.22.2
VLLM_NINJA_VERSION ?= 1.13.2
VLLM_REMOTE_DIR ?= tmp/vllm
VLLM_REMOTE_PORT ?= 8000
VLLM_TUNNEL_PORT ?= 8001
# Remote GPU host. Deliberately no committed default: the ssh alias is a
# personal setting, supplied by the environment (copy .envrc.example to .envrc
# and `direnv allow`, or pass HOST=<ssh-host> per invocation). Remote targets
# fail fast when it is unset.
HOST ?=

# AuditBench v3 canonical settings. Override streams with 1,N per candidate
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
# fails naming every one missing from PATH. It expands to plain shell, so a
# remote recipe embeds it in the ssh command to check the remote host.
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
SPLASH_VERSION ?= 1.7.3
SPLASH_ARCHIVE_SHA256 ?= 1b2d70f105bef2d14887d8257903dd715d630c138711e8afe1ce838e5e849c45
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

STRATA_DIR := strata
# Strata is built from source on the host that serves it, for that host's
# GPUs: the release packages carry no sm_80 code. The tag's commit pins the
# engines, their vendored ggml and the MTP draft layer's checkpoint revision
# (terminal/tools/mtp_fetch.py).
STRATA_VERSION ?= 0.2.21
STRATA_COMMIT ?= d46f5f268f8ed797e83a5c63a69bffbd7a581cf6
export STRATA_VERSION STRATA_COMMIT
STRATA_MODEL_CONF ?= $(STRATA_DIR)/models/$(MODEL).conf
STRATA_REMOTE_DIR ?= tmp/strata
STRATA_REMOTE_PORT ?= 8025
STRATA_TUNNEL_PORT ?= 8026

FREETOKEN_DIR := freetoken
# FreeToken's release wheels (Linux x86_64, CUDA 13): the engine for Python
# 3.12 and the prebuilt kernel cache, each pinned by its release digest.
FREETOKEN_VERSION ?= 0.2.3
FREETOKEN_WHEEL_SHA256 ?= 283e42d23c8a7b845039cca14a02af9097b612198d49f0e0fa5d741332327f46
FREETOKEN_KERNEL_CACHE_SHA256 ?= 5f62a419096098d2a2db35cf7523dfec2cb46af48ebd9432f7109e6ed55e4dfe
FREETOKEN_NINJA_VERSION ?= 1.13.2
export FREETOKEN_VERSION FREETOKEN_WHEEL_SHA256 FREETOKEN_KERNEL_CACHE_SHA256 FREETOKEN_NINJA_VERSION
FREETOKEN_MODEL_CONF ?= $(FREETOKEN_DIR)/models/$(MODEL).conf
FREETOKEN_REMOTE_DIR ?= tmp/freetoken
FREETOKEN_REMOTE_PORT ?= 8027
FREETOKEN_TUNNEL_PORT ?= 8028

LMSTUDIO_DIR := lmstudio
# The operator installs and updates the desktop app and its engines, so the pins
# name the release measured here: bench and capability refuse any other, while
# install and start report the drift and serve it.
LMSTUDIO_VERSION ?= 0.4.25+1
LMSTUDIO_SPLASH_ENGINE_VERSION ?= 1.3.0
LMSTUDIO_MLX_ENGINE_VERSION ?= 1.14.0
export LMSTUDIO_VERSION LMSTUDIO_SPLASH_ENGINE_VERSION LMSTUDIO_MLX_ENGINE_VERSION

OLLAMA_DIR := ollama
# Managed Ollama runtimes, all reviewed releases with per-platform archive
# digests from the release's sha256sum.txt (OLLAMA_ARCHIVE_SHA256 is
# ollama-linux-amd64.tar.zst for the A100, _LINUX_ARM64 the arm64 build,
# _DARWIN the universal ollama-darwin.tgz); ollama-install refuses an
# unverified archive.
# Default 0.40.16, for every profile: Flint off macOS, and llama.cpp b12177,
# past the Metal mul_mat_id fix for nine-expert MoE layers. The M5's MLX
# profiles passed the post-prefill commit memory runaway retest on 0.40.6
# (2026-10-17: three cache-busted deep prefills under a watchdog), which
# 0.33.2, 0.33.3 and 0.34.2 failed; all four passed it again on 0.40.8
# (2026-10-23, ollama/BENCHMARKS.md). 0.40.x keeps a second model index,
# manifests-v2/; 0.40.1's local compat migration rewrote older GGUF tags
# there, which 0.40.3 and later no longer do on load (ollama/AGENTS.md).
OLLAMA_VERSION ?= 0.40.16
OLLAMA_ARCHIVE_SHA256 ?= 87bfafb2acbc89b2e6a1be0a9043de6aa75fb450696f86bc426e65fc448f788d
OLLAMA_ARCHIVE_SHA256_LINUX_ARM64 ?= e45b8e6dcb86cb9f3057396351655079c9a4879b4ced2678c9350d375dcbc224
OLLAMA_ARCHIVE_SHA256_DARWIN ?= a743717494315da7cd352982b805f6b992d4b4452ca117fd5fbf86c4ee46fca0
# Expected active runner slots; must match the OLLAMA_NUM_PARALLEL used at start.
OLLAMA_BENCH_JOBS ?= 1
OLLAMA_BENCH_LOAD_ONLY ?= 0
# Remote Ollama is deliberately separate from both a host's normal Ollama
# installation and this machine's local server. Its guards are causal, not
# ceremonial: start requires an idle GPU and an unclaimed port (preflight),
# pull/bench/capability require the pidfile-owned managed server (preflight),
# bootstrap refuses while that server is running, and stop signals only the
# pidfile-owned process group.
OLLAMA_REMOTE_DIR ?= tmp/ollama
OLLAMA_REMOTE_PORT ?= 11435
OLLAMA_TUNNEL_PORT ?= 11436
OLLAMA_REMOTE_ALLOW_KEY_CREATE ?= 0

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
	@echo "  make status      - Show every local server's status (not the remote ones)"
	@echo "  make lint        - Run all linters (shellcheck + markdownlint + pycompile)"
	@echo "  make test        - Run the unit tests (needs the llm-audit-bench checkout)"
	@echo "  make opencode-config - Regenerate opencode/*/opencode.json from the model configs"
	@echo "  make results-import HARDWARE=<slug> FILE=<json> - Import a retained result into docs/hardware"
	@echo "  make results     - Re-render the docs/hardware page tables from their records"
	@echo "  make all         - Run lint and test"
	@echo "  make clean       - Remove Python bytecode and editor droppings"
	@echo ""
	@echo "  AuditBench v3 and Capability Check v3 run from the sibling"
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
	@echo "    bench       Run AuditBench v3"
	@echo "    capability  Check engine and model compatibility, score audit aptitude"
	@echo "    stop        Stop and verify the GPU, memory and port were released"
	@echo "    bootstrap   Remote only: install the pinned runtime on the host"
	@echo "    tunnel      Remote only: forward a loopback port to the remote server"
	@echo ""
	@echo "  Runtimes and models:"
	@echo "    ollama      Ollama, port 11434; pull goes through the running server"
	@echo "        GGUF:"
	@$(call print_names,$(filter-out $(ollama_mlx),$(call models,$(OLLAMA_DIR))),1)
	@echo "        MLX:"
	@$(call print_names,$(ollama_mlx),1)
	@echo ""
	@echo "    vllm        vLLM on CUDA, port 8000"
	@$(call print_models,$(VLLM_DIR))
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
	@echo "    strata      Strata on Linux NVIDIA, port 8025; install builds the engine for this host's GPUs"
	@$(call print_models,$(STRATA_DIR))
	@echo ""
	@echo "    freetoken   FreeToken on Linux NVIDIA (CUDA 13), port 8027"
	@$(call print_models,$(FREETOKEN_DIR))
	@echo ""
	@echo "    lmstudio    LM Studio, port 1234; install checks the user-installed app and engines"
	@$(call print_models,$(LMSTUDIO_DIR))
	@echo ""
	@echo "  Remote runtimes (HOST=<ssh-host>; models as above; start syncs scripts to the host first):"
	@echo "    vllm-remote    vllm verbs, bootstrap for install, plus tunnel (localhost:$(VLLM_TUNNEL_PORT))"
	@echo "    ollama-remote  ollama verbs, bootstrap for install, plus tunnel (localhost:$(OLLAMA_TUNNEL_PORT) to $(OLLAMA_REMOTE_PORT)); start needs an idle GPU"
	@echo "    strata-remote  strata verbs, bootstrap for install, plus tunnel (localhost:$(STRATA_TUNNEL_PORT) to $(STRATA_REMOTE_PORT)); start needs an idle GPU"
	@echo "    freetoken-remote  freetoken verbs, bootstrap for install, plus tunnel (localhost:$(FREETOKEN_TUNNEL_PORT) to $(FREETOKEN_REMOTE_PORT)); start needs an idle GPU"
	@echo ""

# Every local runtime's server and model lines, one after another; a failing
# one does not hide the rest, but fails the target.
status:
	@rc=0; for r in vllm vllm-metal splash lmstudio ollama ds4 kapitsa strata freetoken; do \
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
	@python3 -m compileall -q $(OLLAMA_DIR) $(VLLM_DIR) $(VLLM_METAL_DIR) $(SPLASH_DIR) \
		$(LMSTUDIO_DIR) $(KAPITSA_DIR) $(STRATA_DIR) opencode tests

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
		OLLAMA_ARCHIVE_SHA256=$(OLLAMA_ARCHIVE_SHA256) \
		OLLAMA_ARCHIVE_SHA256_LINUX_ARM64=$(OLLAMA_ARCHIVE_SHA256_LINUX_ARM64) \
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

# --- Isolated remote Ollama ---
#
# The remote tree owns its binary, model cache, state, and API port. Explicitly
# naming OLLAMA_BIN prevents lib.sh from falling back to a host Ollama install
# when bootstrap has not been run. The fixed values are excluded from
# OLLAMA_ENV so caller environment cannot redirect a remote operation into the
# system installation or another server.
override OLLAMA_REMOTE_RUNTIME_ROOT = $(OLLAMA_REMOTE_DIR)/runtime
override OLLAMA_REMOTE_MODEL_CACHE = $(OLLAMA_REMOTE_DIR)/model-cache
override OLLAMA_REMOTE_STATE_DIR = $(OLLAMA_REMOTE_DIR)/state
override OLLAMA_REMOTE_BIN = $(OLLAMA_REMOTE_RUNTIME_ROOT)/v$(OLLAMA_VERSION)/bin/ollama
override OLLAMA_REMOTE_FIXED_ENV = \
	OLLAMA_VERSION=$(OLLAMA_VERSION) \
	OLLAMA_RUNTIME_ROOT=$(OLLAMA_REMOTE_RUNTIME_ROOT) \
	OLLAMA_BIN=$(OLLAMA_REMOTE_BIN) \
	OLLAMA_MODELS=$(OLLAMA_REMOTE_MODEL_CACHE) \
	OLLAMA_STATE_DIR=$(OLLAMA_REMOTE_STATE_DIR) \
	OLLAMA_LOG=$(OLLAMA_REMOTE_STATE_DIR)/server.log \
	OLLAMA_HOST=127.0.0.1:$(OLLAMA_REMOTE_PORT) \
	OLLAMA_NO_CLOUD=1 \
	OLLAMA_REQUIRE_EXISTING_KEY=$(if $(filter 1,$(OLLAMA_REMOTE_ALLOW_KEY_CREATE)),0,1)

override OLLAMA_REMOTE_RESERVED := OLLAMA_REMOTE_% \
	OLLAMA_DIR OLLAMA_VERSION OLLAMA_ARCHIVE_SHA256 OLLAMA_ARCHIVE_SHA256_% \
	OLLAMA_REMOTE_RUNTIME_ROOT \
	OLLAMA_REMOTE_MODEL_CACHE OLLAMA_REMOTE_STATE_DIR OLLAMA_REMOTE_BIN \
	OLLAMA_REMOTE_FIXED_ENV OLLAMA_REMOTE_RESERVED OLLAMA_ENV \
	OLLAMA_RUNTIME_ROOT OLLAMA_BIN OLLAMA_MODELS OLLAMA_STATE_DIR \
	OLLAMA_PIDFILE OLLAMA_LOG OLLAMA_BASELINE_GPU_FILE OLLAMA_HOST \
	OLLAMA_NO_CLOUD OLLAMA_REQUIRE_EXISTING_KEY OLLAMA_BENCH_BASE
override OLLAMA_ENV = $(strip $(foreach v, \
	$(filter-out $(OLLAMA_REMOTE_RESERVED),$(filter OLLAMA_%,$(.VARIABLES))), \
	$(if $(filter environment% command line,$(origin $(v))),$(v)='\''$($(v))'\'')))

ollama-remote-check:
	@test -n "$(HOST)" || { \
		echo "error: set HOST=<ssh-host> (see .envrc.example)" >&2; \
		exit 1; }
	@$(call require,ssh)
	@test "$(OLLAMA_REMOTE_DIR)" = "tmp/ollama" || { \
		echo "error: OLLAMA_REMOTE_DIR is fixed at tmp/ollama" >&2; \
		exit 1; }
	@test "$(OLLAMA_REMOTE_DIR)" != "$(VLLM_REMOTE_DIR)" || { \
		echo "error: Ollama and vLLM remote directories must differ" >&2; \
		exit 1; }
	@case "$(OLLAMA_REMOTE_PORT)" in \
		"" | *[!0-9]*) echo "error: invalid OLLAMA_REMOTE_PORT" >&2; exit 1 ;; \
	esac
	@case "$(OLLAMA_TUNNEL_PORT)" in \
		"" | *[!0-9]*) echo "error: invalid OLLAMA_TUNNEL_PORT" >&2; exit 1 ;; \
	esac
	@case "$(OLLAMA_REMOTE_ALLOW_KEY_CREATE)" in \
		0 | 1) ;; \
		*) echo "error: OLLAMA_REMOTE_ALLOW_KEY_CREATE must be 0 or 1" >&2; exit 1 ;; \
	esac
	@test "$(OLLAMA_REMOTE_PORT)" -ge 1 \
		-a "$(OLLAMA_REMOTE_PORT)" -le 65535 || { \
		echo "error: OLLAMA_REMOTE_PORT is outside 1-65535" >&2; \
		exit 1; }
	@test "$(OLLAMA_TUNNEL_PORT)" -ge 1 \
		-a "$(OLLAMA_TUNNEL_PORT)" -le 65535 || { \
		echo "error: OLLAMA_TUNNEL_PORT is outside 1-65535" >&2; \
		exit 1; }
	@test "$(OLLAMA_REMOTE_PORT)" != "11434" || { \
		echo "error: remote port 11434 is reserved for the host's normal Ollama" >&2; \
		exit 1; }
	@test "$(OLLAMA_REMOTE_PORT)" != "$(VLLM_REMOTE_PORT)" || { \
		echo "error: remote port $(VLLM_REMOTE_PORT) is reserved for vLLM" >&2; \
		exit 1; }
	@test "$(OLLAMA_TUNNEL_PORT)" != "11434" || { \
		echo "error: local port 11434 is reserved for local Ollama" >&2; \
		exit 1; }
	@test "$(OLLAMA_TUNNEL_PORT)" != "$(VLLM_TUNNEL_PORT)" || { \
		echo "error: local port $(VLLM_TUNNEL_PORT) is reserved for the vLLM tunnel" >&2; \
		exit 1; }
	@test "$(OLLAMA_TUNNEL_PORT)" != "$(VLLM_REMOTE_PORT)" || { \
		echo "error: local port $(VLLM_REMOTE_PORT) is reserved for local vLLM" >&2; \
		exit 1; }
	@test "$(OLLAMA_TUNNEL_PORT)" != "$(OLLAMA_REMOTE_PORT)" || { \
		echo "error: use distinct local and remote Ollama ports" >&2; \
		exit 1; }

# Bootstrap replaces the managed runtime, and doing that under a live server
# is the one remote mutation the deployed preflight cannot gate (it may not
# be deployed yet), so this reads the isolated pidfile directly over ssh. A
# fresh host has no pidfile and passes; a stale pidfile (dead pid) passes.
ollama-remote-stopped-check: ollama-remote-check
	@ssh $(HOST) 'pid=$$(cat $(OLLAMA_REMOTE_STATE_DIR)/server.pid 2>/dev/null || true); \
		if [ -n "$$pid" ] && kill -0 "$$pid" 2>/dev/null; then \
			echo "error: managed remote Ollama is running (pid $$pid); stop it first:" >&2; \
			echo "  make ollama-remote-stop HOST=$(HOST)" >&2; \
			exit 1; \
		fi'

# runtime/, model-cache/, and state/ are remote-owned. rsync excludes preserve
# them while --delete removes stale deployed scripts and model profiles.
#
# Deploying is legal while the server runs: the excludes keep it away from
# everything the live process owns, scripts are read per invocation, and
# pull/bench/capability need current scripts against the running server.
ollama-remote-deploy: ollama-remote-check
	@$(call require,rsync)
	@rsync -a --delete \
		--exclude runtime --exclude model-cache --exclude state \
		--exclude __pycache__ \
		./$(OLLAMA_DIR)/ $(HOST):$(OLLAMA_REMOTE_DIR)/
	@ssh $(HOST) 'chmod +x $(OLLAMA_REMOTE_DIR)/*.sh $(OLLAMA_REMOTE_DIR)/*.py'
	@echo "deployed scripts to $(HOST):$(OLLAMA_REMOTE_DIR)"

# bench and capability only: the harness modules from the llm-audit-bench
# checkout, beside the adapters that import them as adjacent files with no
# PYTHONPATH on the remote host. Serving never needs the checkout.
ollama-remote-harness: ollama-remote-check audit-bench-check
	@rsync -a "$(AUDIT_BENCH_SRC)/audit_bench.py" "$(AUDIT_BENCH_SRC)/capability_check.py" \
		$(HOST):$(OLLAMA_REMOTE_DIR)/

ollama-remote-bootstrap: ollama-remote-stopped-check ollama-remote-deploy
	@ssh $(HOST) '$(call require,curl tar) $(OLLAMA_REMOTE_FIXED_ENV) \
		OLLAMA_ARCHIVE_SHA256=$(OLLAMA_ARCHIVE_SHA256) \
		$(OLLAMA_REMOTE_DIR)/install.sh'

# start/pull/bench/capability deploy because they execute current repo files.
# stop/status/logs/tunnel never deploy: inspection and teardown must not mutate
# the remote tree as a side effect.
ollama-remote-start: ollama-remote-check ollama-model-check ollama-remote-deploy
	@ssh $(HOST) '$(call require,curl) $(OLLAMA_REMOTE_FIXED_ENV) \
		$(OLLAMA_REMOTE_DIR)/preflight.sh idle && \
		$(OLLAMA_ENV) $(OLLAMA_REMOTE_FIXED_ENV) \
		$(OLLAMA_REMOTE_DIR)/run.sh $(MODEL)'

ollama-remote-pull: ollama-remote-check ollama-model-check ollama-remote-deploy
	@ssh $(HOST) '$(call require,curl) $(OLLAMA_REMOTE_FIXED_ENV) \
		$(OLLAMA_REMOTE_DIR)/preflight.sh managed && \
		$(OLLAMA_ENV) $(OLLAMA_REMOTE_FIXED_ENV) \
		$(OLLAMA_REMOTE_DIR)/pull.sh $(MODEL)'

ollama-remote-stop: ollama-remote-check
	@ssh $(HOST) '$(OLLAMA_REMOTE_FIXED_ENV) $(OLLAMA_REMOTE_DIR)/stop.sh'

ollama-remote-status: ollama-remote-check
	@ssh $(HOST) '$(call require,curl python3) $(OLLAMA_REMOTE_FIXED_ENV) $(OLLAMA_REMOTE_DIR)/status.sh'

ollama-remote-logs: ollama-remote-check
	@ssh $(HOST) 'tail -f $(OLLAMA_REMOTE_STATE_DIR)/server.log'

ollama-remote-bench: ollama-remote-check ollama-model-check ollama-remote-deploy \
	ollama-remote-harness
	@ssh $(HOST) '$(call require,curl python3) $(OLLAMA_REMOTE_FIXED_ENV) \
		$(OLLAMA_REMOTE_DIR)/preflight.sh managed && \
		$(OLLAMA_ENV) $(AUDIT_BENCH_ENV) $(OLLAMA_REMOTE_FIXED_ENV) \
		python3 $(OLLAMA_REMOTE_DIR)/bench.py $(MODEL)'

ollama-remote-capability: ollama-remote-check ollama-model-check ollama-remote-deploy \
	ollama-remote-harness
	@ssh $(HOST) '$(call require,python3) $(OLLAMA_ENV) $(CAPABILITY_ENV) $(OLLAMA_REMOTE_FIXED_ENV) \
		python3 $(OLLAMA_REMOTE_DIR)/capability.py $(MODEL)'

# The ports cannot collide with local Ollama (11434) or the vLLM tunnel (8001).
# ExitOnForwardFailure prevents a misleading live ssh process when bind fails.
ollama-remote-tunnel: ollama-remote-check
	@echo "forwarding localhost:$(OLLAMA_TUNNEL_PORT) -> $(HOST):$(OLLAMA_REMOTE_PORT) (Ctrl-C to stop)"
	@ssh -o ExitOnForwardFailure=yes -N \
		-L 127.0.0.1:$(OLLAMA_TUNNEL_PORT):127.0.0.1:$(OLLAMA_REMOTE_PORT) \
		$(HOST)

# --- Local vLLM (CUDA) ---

# Model selection is mandatory: there is no default model, so start, bench, and
# capability fail fast rather than acting on an arbitrary model.
vllm-model-check:
	@test -n "$(MODEL)" || { \
		echo "error: set MODEL=<name>" >&2; \
		echo "available:" >&2; \
		echo "  $(patsubst $(VLLM_DIR)/models/%.conf,%,$(wildcard $(VLLM_DIR)/models/*.conf))" >&2; \
		exit 1; }
	@test -f "$(VLLM_DIR)/models/$(MODEL).conf" || { \
		echo "error: no such vLLM model config: $(MODEL)" >&2; \
		echo "MODEL names models/<name>.conf, not the served model ID" >&2; \
		echo "available:" >&2; \
		echo "  $(patsubst $(VLLM_DIR)/models/%.conf,%,$(wildcard $(VLLM_DIR)/models/*.conf))" >&2; \
		exit 1; }

# The managed venv at the pins below. Start never installs and never downloads:
# install and pull are the only steps that fetch anything.
vllm-install:
	@VLLM_VERSION=$(VLLM_VERSION) \
		VLLM_TRANSFORMERS_VERSION=$(VLLM_TRANSFORMERS_VERSION) \
		VLLM_NINJA_VERSION=$(VLLM_NINJA_VERSION) \
		./$(VLLM_DIR)/install.sh

vllm-pull: vllm-model-check
	@$(call require,python3)
	@./$(VLLM_DIR)/pull.sh $(MODEL)

vllm-start: vllm-model-check
	@$(call require,python3)
	@VLLM_VERSION=$(VLLM_VERSION) ./$(VLLM_DIR)/run.sh $(MODEL)

vllm-stop:
	@./$(VLLM_DIR)/stop.sh

vllm-status:
	@$(call require,curl python3)
	@./$(VLLM_DIR)/status.sh

vllm-logs:
	@tail -f "$${XDG_STATE_HOME:-$${HOME}/.local/state}/vllm/server.log"

vllm-bench: vllm-model-check audit-bench-check
	@$(call require,python3)
	@VLLM_VERSION=$(VLLM_VERSION) \
		VLLM_TRANSFORMERS_VERSION=$(VLLM_TRANSFORMERS_VERSION) \
		$(AUDIT_BENCH_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		./$(VLLM_DIR)/bench.py $(MODEL)

vllm-capability: vllm-model-check audit-bench-check
	@$(call require,python3)
	@$(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		python3 ./$(VLLM_DIR)/capability.py $(MODEL)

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

# --- Strata (Linux, NVIDIA) ---

strata-model-check:
	@test -n "$(MODEL)" -a -f "$(STRATA_MODEL_CONF)" || { \
		echo "error: set MODEL to a Strata config name:" >&2; \
		echo "  $(patsubst $(STRATA_DIR)/models/%.conf,%,$(wildcard $(STRATA_DIR)/models/*.conf))" >&2; \
		exit 1; }

strata-install:
	@$(call require,python3 git nvidia-smi)
	@./$(STRATA_DIR)/install.sh

strata-pull: strata-model-check
	@$(call require,python3)
	@STRATA_MODEL_CONF="$(STRATA_MODEL_CONF)" ./$(STRATA_DIR)/pull.sh $(MODEL)

strata-start: strata-model-check
	@$(call require,python3 nvidia-smi)
	@STRATA_MODEL_CONF="$(STRATA_MODEL_CONF)" ./$(STRATA_DIR)/run.sh $(MODEL)

strata-stop:
	@$(call require,python3 nvidia-smi)
	@./$(STRATA_DIR)/stop.sh

strata-status:
	@$(call require,python3)
	@./$(STRATA_DIR)/status.sh

strata-logs:
	@tail -f "$${STRATA_STATE_DIR:-$${XDG_STATE_HOME:-$${HOME}/.local/state}/strata}/server.log"

strata-bench: strata-model-check audit-bench-check
	@$(call require,python3)
	@STRATA_MODEL_CONF="$(STRATA_MODEL_CONF)" $(AUDIT_BENCH_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		bash -c 'source strata/lib.sh; exec python3 strata/bench.py "$$1"' bash $(MODEL)

strata-capability: strata-model-check audit-bench-check
	@$(call require,python3)
	@STRATA_MODEL_CONF="$(STRATA_MODEL_CONF)" $(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		bash -c 'source strata/lib.sh; exec python3 strata/capability.py "$$1"' bash $(MODEL)

# --- Isolated remote Strata ---
#
# The remote tree owns the source build, its venv, the model files and the
# state, and serves on its own port; deploy excludes data/ and state/ so
# rsync --delete never touches them. The fixed values cannot be overridden
# from the caller's environment; STRATA_ENV forwards only the caller's model
# overrides. start/pull/bench/capability deploy; stop/status/logs/tunnel never
# do, as for the other remote runtimes.
override STRATA_REMOTE_FIXED_ENV = \
	STRATA_DATA_DIR=$$HOME/$(STRATA_REMOTE_DIR)/data \
	STRATA_STATE_DIR=$$HOME/$(STRATA_REMOTE_DIR)/state \
	STRATA_PORT=$(STRATA_REMOTE_PORT) \
	STRATA_VERSION=$(STRATA_VERSION) STRATA_COMMIT=$(STRATA_COMMIT) \
	HF_HUB_VERSION=$(HF_HUB_VERSION)
override STRATA_RESERVED := STRATA_DIR STRATA_VERSION STRATA_COMMIT STRATA_MODEL_CONF \
	STRATA_REMOTE_% STRATA_TUNNEL_PORT STRATA_RESERVED STRATA_ENV \
	STRATA_DATA_DIR STRATA_STATE_DIR STRATA_PORT
override STRATA_ENV = $(strip $(foreach v, \
	$(filter-out $(STRATA_RESERVED),$(filter STRATA_%,$(.VARIABLES))), \
	$(if $(filter environment% command line,$(origin $(v))),$(v)='\''$($(v))'\'')))

strata-remote-check:
	@test -n "$(HOST)" || { \
		echo "error: set HOST=<ssh-host> (see .envrc.example)" >&2; \
		exit 1; }
	@$(call require,ssh)
	@test "$(STRATA_TUNNEL_PORT)" != "$(STRATA_REMOTE_PORT)" || { \
		echo "error: use distinct local and remote Strata ports" >&2; \
		exit 1; }

strata-remote-deploy: strata-remote-check
	@$(call require,rsync)
	@rsync -a --delete --exclude data --exclude state --exclude __pycache__ \
		./$(STRATA_DIR)/ $(HOST):$(STRATA_REMOTE_DIR)/
	@ssh $(HOST) 'chmod +x $(STRATA_REMOTE_DIR)/*.sh $(STRATA_REMOTE_DIR)/*.py'
	@echo "deployed to $(HOST):$(STRATA_REMOTE_DIR)"

# bench and capability only, as ollama-remote-harness.
strata-remote-harness: strata-remote-check audit-bench-check
	@rsync -a "$(AUDIT_BENCH_SRC)/audit_bench.py" "$(AUDIT_BENCH_SRC)/capability_check.py" \
		$(HOST):$(STRATA_REMOTE_DIR)/

# Install refuses a live managed server itself (runtime.py require_stopped).
strata-remote-bootstrap: strata-remote-check strata-remote-deploy
	@ssh $(HOST) '$(call require,python3 git nvidia-smi) $(STRATA_REMOTE_FIXED_ENV) \
		$(STRATA_REMOTE_DIR)/install.sh'

strata-remote-pull: strata-remote-check strata-model-check strata-remote-deploy
	@ssh $(HOST) '$(call require,python3) $(STRATA_ENV) $(STRATA_REMOTE_FIXED_ENV) \
		$(STRATA_REMOTE_DIR)/pull.sh $(MODEL)'

strata-remote-start: strata-remote-check strata-model-check strata-remote-deploy
	@ssh $(HOST) '$(call require,python3 nvidia-smi) $(STRATA_ENV) $(STRATA_REMOTE_FIXED_ENV) \
		$(STRATA_REMOTE_DIR)/run.sh $(MODEL)'

strata-remote-stop: strata-remote-check
	@ssh $(HOST) '$(STRATA_REMOTE_FIXED_ENV) $(STRATA_REMOTE_DIR)/stop.sh'

strata-remote-status: strata-remote-check
	@ssh $(HOST) '$(STRATA_REMOTE_FIXED_ENV) $(STRATA_REMOTE_DIR)/status.sh'

strata-remote-logs: strata-remote-check
	@ssh $(HOST) 'tail -f $(STRATA_REMOTE_DIR)/state/server.log'

strata-remote-bench: strata-remote-check strata-model-check strata-remote-deploy strata-remote-harness
	@ssh $(HOST) '$(call require,python3) $(STRATA_ENV) $(AUDIT_BENCH_ENV) $(STRATA_REMOTE_FIXED_ENV) \
		python3 $(STRATA_REMOTE_DIR)/bench.py $(MODEL)'

strata-remote-capability: strata-remote-check strata-model-check strata-remote-deploy \
	strata-remote-harness
	@ssh $(HOST) '$(call require,python3) $(STRATA_ENV) $(CAPABILITY_ENV) $(STRATA_REMOTE_FIXED_ENV) \
		python3 $(STRATA_REMOTE_DIR)/capability.py $(MODEL)'

# Both ends bind loopback; the server has no authentication.
strata-remote-tunnel: strata-remote-check
	@echo "forwarding localhost:$(STRATA_TUNNEL_PORT) -> $(HOST):$(STRATA_REMOTE_PORT) (Ctrl-C to stop)"
	@ssh -N -T -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=3 \
		-L 127.0.0.1:$(STRATA_TUNNEL_PORT):127.0.0.1:$(STRATA_REMOTE_PORT) \
		$(HOST)

# --- FreeToken (Linux x86_64, NVIDIA, CUDA 13) ---

freetoken-model-check:
	@test -n "$(MODEL)" -a -f "$(FREETOKEN_MODEL_CONF)" || { \
		echo "error: set MODEL to a FreeToken config name:" >&2; \
		echo "  $(patsubst $(FREETOKEN_DIR)/models/%.conf,%,$(wildcard $(FREETOKEN_DIR)/models/*.conf))" >&2; \
		exit 1; }

freetoken-install:
	@$(call require,python3 nvidia-smi)
	@./$(FREETOKEN_DIR)/install.sh

freetoken-pull: freetoken-model-check
	@$(call require,python3)
	@FREETOKEN_MODEL_CONF="$(FREETOKEN_MODEL_CONF)" ./$(FREETOKEN_DIR)/pull.sh $(MODEL)

freetoken-start: freetoken-model-check
	@$(call require,python3 nvidia-smi)
	@FREETOKEN_MODEL_CONF="$(FREETOKEN_MODEL_CONF)" ./$(FREETOKEN_DIR)/run.sh $(MODEL)

freetoken-stop:
	@$(call require,python3 nvidia-smi)
	@./$(FREETOKEN_DIR)/stop.sh

freetoken-status:
	@$(call require,python3)
	@./$(FREETOKEN_DIR)/status.sh

freetoken-logs:
	@tail -f "$${FREETOKEN_STATE_DIR:-$${XDG_STATE_HOME:-$${HOME}/.local/state}/freetoken}/server.log"

freetoken-bench: freetoken-model-check audit-bench-check
	@$(call require,python3)
	@FREETOKEN_MODEL_CONF="$(FREETOKEN_MODEL_CONF)" $(AUDIT_BENCH_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		bash -c 'source freetoken/lib.sh; exec python3 freetoken/bench.py "$$1"' bash $(MODEL)

freetoken-capability: freetoken-model-check audit-bench-check
	@$(call require,python3)
	@FREETOKEN_MODEL_CONF="$(FREETOKEN_MODEL_CONF)" $(CAPABILITY_ENV) PYTHONPATH="$(AUDIT_BENCH_SRC)" \
		bash -c 'source freetoken/lib.sh; exec python3 freetoken/capability.py "$$1"' bash $(MODEL)

# --- Isolated remote FreeToken ---
#
# The remote tree owns the venv, the wheels, the model files and the state,
# and serves on its own port; deploy excludes data/ and state/ so rsync
# --delete never touches them. The fixed values cannot be overridden from the
# caller's environment; FREETOKEN_ENV forwards only the caller's model
# overrides. start/pull/bench/capability deploy; stop/status/logs/tunnel never
# do, as for the other remote runtimes.
override FREETOKEN_REMOTE_FIXED_ENV = \
	FREETOKEN_DATA_DIR=$$HOME/$(FREETOKEN_REMOTE_DIR)/data \
	FREETOKEN_STATE_DIR=$$HOME/$(FREETOKEN_REMOTE_DIR)/state \
	FREETOKEN_PORT=$(FREETOKEN_REMOTE_PORT) \
	FREETOKEN_VERSION=$(FREETOKEN_VERSION) FREETOKEN_WHEEL_SHA256=$(FREETOKEN_WHEEL_SHA256) \
	FREETOKEN_KERNEL_CACHE_SHA256=$(FREETOKEN_KERNEL_CACHE_SHA256) \
	FREETOKEN_NINJA_VERSION=$(FREETOKEN_NINJA_VERSION)
override FREETOKEN_RESERVED := FREETOKEN_DIR FREETOKEN_VERSION FREETOKEN_WHEEL_SHA256 \
	FREETOKEN_KERNEL_CACHE_SHA256 FREETOKEN_NINJA_VERSION FREETOKEN_MODEL_CONF \
	FREETOKEN_REMOTE_% FREETOKEN_TUNNEL_PORT FREETOKEN_RESERVED FREETOKEN_ENV \
	FREETOKEN_DATA_DIR FREETOKEN_STATE_DIR FREETOKEN_PORT
override FREETOKEN_ENV = $(strip $(foreach v, \
	$(filter-out $(FREETOKEN_RESERVED),$(filter FREETOKEN_%,$(.VARIABLES))), \
	$(if $(filter environment% command line,$(origin $(v))),$(v)='\''$($(v))'\'')))

freetoken-remote-check:
	@test -n "$(HOST)" || { \
		echo "error: set HOST=<ssh-host> (see .envrc.example)" >&2; \
		exit 1; }
	@$(call require,ssh)
	@test "$(FREETOKEN_TUNNEL_PORT)" != "$(FREETOKEN_REMOTE_PORT)" || { \
		echo "error: use distinct local and remote FreeToken ports" >&2; \
		exit 1; }

freetoken-remote-deploy: freetoken-remote-check
	@$(call require,rsync)
	@rsync -a --delete --exclude data --exclude state --exclude __pycache__ \
		./$(FREETOKEN_DIR)/ $(HOST):$(FREETOKEN_REMOTE_DIR)/
	@ssh $(HOST) 'chmod +x $(FREETOKEN_REMOTE_DIR)/*.sh $(FREETOKEN_REMOTE_DIR)/*.py'
	@echo "deployed to $(HOST):$(FREETOKEN_REMOTE_DIR)"

# bench and capability only, as ollama-remote-harness.
freetoken-remote-harness: freetoken-remote-check audit-bench-check
	@rsync -a "$(AUDIT_BENCH_SRC)/audit_bench.py" "$(AUDIT_BENCH_SRC)/capability_check.py" \
		$(HOST):$(FREETOKEN_REMOTE_DIR)/

# Install refuses a live managed server itself (runtime.py require_stopped).
freetoken-remote-bootstrap: freetoken-remote-check freetoken-remote-deploy
	@ssh $(HOST) '$(call require,python3 nvidia-smi) $(FREETOKEN_REMOTE_FIXED_ENV) \
		$(FREETOKEN_REMOTE_DIR)/install.sh'

freetoken-remote-pull: freetoken-remote-check freetoken-model-check freetoken-remote-deploy
	@ssh $(HOST) '$(call require,python3) $(FREETOKEN_ENV) $(FREETOKEN_REMOTE_FIXED_ENV) \
		$(FREETOKEN_REMOTE_DIR)/pull.sh $(MODEL)'

freetoken-remote-start: freetoken-remote-check freetoken-model-check freetoken-remote-deploy
	@ssh $(HOST) '$(call require,python3 nvidia-smi) $(FREETOKEN_ENV) $(FREETOKEN_REMOTE_FIXED_ENV) \
		$(FREETOKEN_REMOTE_DIR)/run.sh $(MODEL)'

freetoken-remote-stop: freetoken-remote-check
	@ssh $(HOST) '$(FREETOKEN_REMOTE_FIXED_ENV) $(FREETOKEN_REMOTE_DIR)/stop.sh'

freetoken-remote-status: freetoken-remote-check
	@ssh $(HOST) '$(FREETOKEN_REMOTE_FIXED_ENV) $(FREETOKEN_REMOTE_DIR)/status.sh'

freetoken-remote-logs: freetoken-remote-check
	@ssh $(HOST) 'tail -f $(FREETOKEN_REMOTE_DIR)/state/server.log'

freetoken-remote-bench: freetoken-remote-check freetoken-model-check freetoken-remote-deploy \
	freetoken-remote-harness
	@ssh $(HOST) '$(call require,python3) $(FREETOKEN_ENV) $(AUDIT_BENCH_ENV) $(FREETOKEN_REMOTE_FIXED_ENV) \
		python3 $(FREETOKEN_REMOTE_DIR)/bench.py $(MODEL)'

freetoken-remote-capability: freetoken-remote-check freetoken-model-check freetoken-remote-deploy \
	freetoken-remote-harness
	@ssh $(HOST) '$(call require,python3) $(FREETOKEN_ENV) $(CAPABILITY_ENV) $(FREETOKEN_REMOTE_FIXED_ENV) \
		python3 $(FREETOKEN_REMOTE_DIR)/capability.py $(MODEL)'

# Both ends bind loopback; the server has no authentication.
freetoken-remote-tunnel: freetoken-remote-check
	@echo "forwarding localhost:$(FREETOKEN_TUNNEL_PORT) -> $(HOST):$(FREETOKEN_REMOTE_PORT) (Ctrl-C to stop)"
	@ssh -N -T -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=3 \
		-L 127.0.0.1:$(FREETOKEN_TUNNEL_PORT):127.0.0.1:$(FREETOKEN_REMOTE_PORT) \
		$(HOST)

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

# --- Remote vLLM host ---
#
# The same scripts, executed on another machine. They are host-adaptive, so the
# remote copy needs no edits: the launcher derives backend, KV dtype and memory
# policy from that machine's GPU.
#
# venv/ is never synced. It holds gigabytes of platform-specific CUDA wheels
# and belongs to the remote host; vllm-remote-bootstrap creates it there.
#
# VLLM_ENV forwards the caller's VLLM_* overrides across the ssh boundary.
# ssh does not pass environment by default and sshd's AcceptEnv is restrictive,
# so without this every documented override (VLLM_MAX_LEN=... make vllm-...)
# silently does nothing remotely while working locally -- the remote server
# comes up on the config defaults and looks like it honoured the request.
#
# Only variables the caller actually set are forwarded, so an untouched one
# expands to nothing rather than to an empty assignment that would clobber the
# model config's ${VAR:-default}. The names below configure make itself rather
# than the launcher and are excluded: they are already interpolated into the
# recipes. MODEL is not a VLLM_* variable and is passed as run.sh's positional
# argument instead.
#
# Values are interpolated inside the recipe's own single quotes, each wrapped
# as '\''value'\'' so the remote shell receives it quoted: VLLM_SAMPLING
# carries spaces. A value containing a single quote is not supported.
VLLM_MAKE_VARS := VLLM_DIR VLLM_VERSION \
	VLLM_TRANSFORMERS_VERSION VLLM_NINJA_VERSION VLLM_REMOTE_DIR VLLM_REMOTE_PORT \
	VLLM_TUNNEL_PORT VLLM_ENV VLLM_MAKE_VARS VLLM_VENV
VLLM_ENV = $(strip $(foreach v, \
	$(filter-out $(VLLM_MAKE_VARS),$(filter VLLM_%,$(.VARIABLES))), \
	$(if $(filter environment% command line,$(origin $(v))),$(v)='\''$($(v))'\'')))

vllm-remote-check:
	@test -n "$(HOST)" || { \
		echo "error: set HOST=<ssh-host> (see .envrc.example)" >&2; \
		exit 1; }
	@$(call require,ssh)

# The remote venv lives inside the deployed tree, which owns everything the
# remote server runs; the host's own vllm is never used.
override VLLM_REMOTE_VENV = VLLM_VENV="$$HOME/$(VLLM_REMOTE_DIR)/venv"

# The deployed install.sh, the same one vllm-install runs locally.
vllm-remote-bootstrap: vllm-remote-check vllm-remote-deploy
	@ssh $(HOST) '$(VLLM_REMOTE_VENV) VLLM_VERSION=$(VLLM_VERSION) \
		VLLM_TRANSFORMERS_VERSION=$(VLLM_TRANSFORMERS_VERSION) \
		VLLM_NINJA_VERSION=$(VLLM_NINJA_VERSION) \
		$(VLLM_REMOTE_DIR)/install.sh'

vllm-remote-deploy: vllm-remote-check
	@$(call require,rsync)
	@rsync -a --delete --exclude venv --exclude __pycache__ \
		./$(VLLM_DIR)/ $(HOST):$(VLLM_REMOTE_DIR)/
	@ssh $(HOST) 'chmod +x $(VLLM_REMOTE_DIR)/*.sh $(VLLM_REMOTE_DIR)/*.py'
	@echo "deployed to $(HOST):$(VLLM_REMOTE_DIR)"

# bench and capability only, as ollama-remote-harness.
vllm-remote-harness: vllm-remote-check audit-bench-check
	@rsync -a "$(AUDIT_BENCH_SRC)/audit_bench.py" "$(AUDIT_BENCH_SRC)/capability_check.py" \
		$(HOST):$(VLLM_REMOTE_DIR)/

# The internal vllm-remote-deploy step precedes targets that execute repo
# scripts the caller may have edited: bootstrap, pull, start, bench, and
# capability. A stale
# remote copy is indistinguishable from a broken change, and the idempotent
# rsync is cheap insurance.
#
# The other remote verbs deliberately do NOT deploy. stop and status run against
# a server that on a shared host may not be the caller's, and deploy is
# rsync --delete: a teardown or a read-only status must not mutate the remote
# tree as a side effect. logs and tunnel run no repo script (tail, ssh -L).
vllm-remote-pull: vllm-remote-check vllm-model-check vllm-remote-deploy
	@ssh $(HOST) '$(call require,python3) $(VLLM_ENV) $(VLLM_REMOTE_VENV) \
		$(VLLM_REMOTE_DIR)/pull.sh $(MODEL)'

vllm-remote-start: vllm-remote-check vllm-model-check vllm-remote-deploy
	@ssh $(HOST) '$(call require,python3) VLLM_VERSION=$(VLLM_VERSION) $(VLLM_ENV) $(VLLM_REMOTE_VENV) \
		$(VLLM_REMOTE_DIR)/run.sh $(MODEL)'

vllm-remote-stop: vllm-remote-check
	@ssh $(HOST) '$(VLLM_REMOTE_DIR)/stop.sh'

vllm-remote-status: vllm-remote-check
	@ssh $(HOST) '$(call require,curl python3) $(VLLM_REMOTE_DIR)/status.sh'

vllm-remote-logs: vllm-remote-check
	@ssh $(HOST) 'tail -f "$${XDG_STATE_HOME:-$$HOME/.local/state}/vllm/server.log"'

vllm-remote-bench: vllm-remote-check vllm-model-check vllm-remote-deploy vllm-remote-harness
	@ssh $(HOST) 'VLLM_VERSION=$(VLLM_VERSION) \
		VLLM_TRANSFORMERS_VERSION=$(VLLM_TRANSFORMERS_VERSION) \
		$(VLLM_ENV) $(AUDIT_BENCH_ENV) \
		$(VLLM_REMOTE_DIR)/venv/bin/python $(VLLM_REMOTE_DIR)/bench.py $(MODEL)'

vllm-remote-capability: vllm-remote-check vllm-model-check vllm-remote-deploy \
	vllm-remote-harness
	@ssh $(HOST) '$(VLLM_ENV) $(CAPABILITY_ENV) \
		$(VLLM_REMOTE_DIR)/venv/bin/python \
		$(VLLM_REMOTE_DIR)/capability.py $(MODEL)'

# Forward the remote endpoint to this machine. Both ends bind loopback only, so
# a tunnel is the supported way to reach it -- the server has no authentication.
#
# The local side defaults to 8001, not 8000: a local vLLM server already owns
# 8000, and reusing it makes ssh fail with "bind: Address already in use".
# Override with VLLM_TUNNEL_PORT to forward somewhere else. SSH keepalives make
# a dead tunnel exit within about 90 seconds; this target does not reconnect.
vllm-remote-tunnel: vllm-remote-check
	@echo "forwarding localhost:$(VLLM_TUNNEL_PORT) -> $(HOST):$(VLLM_REMOTE_PORT) (Ctrl-C to stop)"
	@ssh -N -T \
		-o ExitOnForwardFailure=yes \
		-o ServerAliveInterval=30 \
		-o ServerAliveCountMax=3 \
		-o ConnectTimeout=10 \
		-L 127.0.0.1:$(VLLM_TUNNEL_PORT):127.0.0.1:$(VLLM_REMOTE_PORT) \
		$(HOST)

# --- All ---

all: lint test
