# vLLM-Metal server

Script-managed [vLLM-Metal](https://github.com/vllm-project/vllm-metal)
server: the official community vLLM hardware plugin for Apple Silicon,
serving MLX-format models through vLLM's engine, scheduler, and
OpenAI-compatible API on Metal.

## Why this runtime

The Ollama MLX baseline measured two structural gaps on the M5 Max: the
MLX runner serializes every request through one slot, and nothing bounds
KV growth against physical memory -- a native-context
prefill exhausted 128 GB of unified memory and hard-reset the machine.
vLLM-Metal addresses both by construction: continuous batching with a
paged KV cache, and an up-front KV budget planned from
`--gpu-memory-utilization` at startup, so an unfittable context refuses to
start instead of taking the host down mid-prefill.

The M5 NAX prefill kernel (merged upstream 2026-08-19) engages
automatically on M5 GPUs for fp16/bf16 MHA/GQA/MQA prefill;
`VLLM_METAL_DISABLE_NAX=1` forces the tiled fallback for A/B comparison.
Hybrid GDN layers do not use it, so Qwen3.x-class hybrids gain little.

## Usage

```bash
make vllm-metal-install                        # pinned venv (one time)
make vllm-metal-pull  MODEL=granite4.2-30b-4bit   # pinned model revision
make vllm-metal-start MODEL=granite4.2-30b-4bit
make vllm-metal-status
make vllm-metal-bench MODEL=granite4.2-30b-4bit
make vllm-metal-stop
```

The benchmark follows the shared
[AuditBench v3](https://github.com/tuminoid/llm-audit-bench)
protocol. It proves near-ceiling capacity, then measures agent sessions at 1x
and the serving concurrency: sessions/hour, and prefill and decode rates as
the context grows.

The server binds loopback on the launcher's port (`start.sh`) with no
authentication; do not expose it.

## Using it from opencode

The generated provider `vllm-metal` lists every config here, keyed by
`VLLM_SERVED_NAME`. See [opencode/README.md](../opencode/README.md).

```bash
OPENCODE_CONFIG=/path/to/llm-local-servers/opencode/vllm-metal/opencode.json opencode
```

## Pinning

Everything is pinned in the root Makefile and verified by `install.sh`:

| Component | Pin |
| -- | -- |
| vllm-metal | `VLLM_METAL_VERSION`, wheel sha256 from the GitHub release |
| vllm | `VLLM_METAL_VLLM_VERSION`, the prebuilt macOS arm64 wheel, sha256 verified |
| mlx | exact release declared by the plugin wheel (ABI-locked) |
| mlx-lm | git SHA declared by the plugin wheel |
| model weights | HF revision in `models/<name>.conf`, fetched by `pull.sh` |

Since 0.28.0 upstream numbers the plugin after its vLLM core version and
ships NAX prefill in stable releases (it was dev-only before, which is why
earlier pins were exact `v0.3.0.dev*` builds). The venv lives at
`~/.local/share/vllm-metal/venv` and is recreated from scratch on any pin
change; upstream's `curl | bash` installer is deliberately not used.

Model weights are downloaded with the host's `hf` CLI, else the managed
venv's, into `~/.local/share/vllm-metal/models/<config-name>/` at the
pinned revision.
The HF cache is treated as read-only and never served from.

## Memory policy

On unified memory the utilization fraction is the engine's whole footprint
budget, resolved against Metal's recommended working-set limit (~106 GB on
a 128 GB host). The launcher's default fraction for hosts of 96 GB or more
(`start.sh`) is the measured four-full-context operating point for the
retired qwen3.8 8-bit checkpoint on the M5 Max (its records in
BENCHMARKS.md's git history):
a 1,061,760-token paged pool (4.05x a native 262,144 sequence), a 98 GB
footprint planned at startup, and ~28 GB left over, with memory pressure
nominal under load. The default admission cap is the measured decode sweet
spot on that pool, 5 sequences: 76-79 tok/s aggregate at ~15-16 tok/s per
stream, where 6 streams consistently measured *below* 5 and 8 trades
per-stream speed for a 84.7 peak. Five jobs stay preemption-free while
they average under ~212k tokens. Smaller hosts get a lower fraction and
fewer sequences.

The fraction buys KV capacity only: prefill and decode rates measured
identical at 0.60, 0.80, and 0.91. Lower it per run
(`VLLM_GPU_UTIL=0.6 make vllm-metal-start ...`) when running beside other
memory-heavy work; the engine plans the whole footprint up front and
refuses to start when a full-length sequence does not fit, so a wrong
value fails loudly at startup -- the Ollama MLX runner's mid-prefill host
reset is structurally impossible here.

There is no compute-capability or VRAM probing: every Apple Silicon host takes
the same code path, differing only in the memory budget derived from `sysctl
hw.memsize`.

## Prefix caching

`VLLM_PREFIX_CACHING` controls automatic prefix caching per run: `1`
opts in, `0` forces off, empty keeps the engine default (on for dense
models; for hybrid GDN models the resolved default depends on the core
version -- off at 0.27.1, where align-mode caching was opt-in and
experimental). Every model conf
pins its decided value explicitly so a core bump cannot silently change
the resolved mode: dense models pin `1` (their measured default), and
the hybrids pin `1` too, following the align-mode APC decision below,
made on the qwen3.6 and qwen3.8 profiles that have since left this
runtime (Splash serves both models on the M5). The environment override
below still wins.

```bash
VLLM_PREFIX_CACHING=1 make vllm-metal-start MODEL=granite4.2-30b-4bit
```

For hybrid GDN models the opt-in carries GDN state in the pool. Align mode
addresses recurrent state by scheduler block, so every pool block holds a
state slab besides its KV pages; the conf declares the effective figure as
`VLLM_KV_BYTES_PER_TOKEN_APC` and the launcher's utilization inversion uses
it, so the full-native-sequence budget stays honest. Since plugin 0.30.0
KV and state share one cache, and the figure is the planner's backing over
its pool: for the since-dropped ornith1.5-35b-a3b-4bit 21,038 B/token
against 20,480 plain, which planned a 1,403,241-token pool (5.35x
admission). Plugin 0.29.0 kept
separate state pools (42,838 B/token on the since-dropped qwen3.6
profile).

Its gate history -- the 2026-08 decode decay, its fix, and the re-gates on
each plugin release -- is in
[BENCHMARKS.md](BENCHMARKS.md#align-mode-prefix-caching-gates-2026-08-24-to-2026-09-27).

## Runtime state

Pidfile and log live in `~/.local/state/vllm-metal/` and are scoped to one
run: start truncates the log, a clean stop removes it, and a failed
startup or teardown preserves it as evidence. Teardown is verified by the
emptied process group -- on unified memory the process group owns the Metal
allocations, so an empty group is the release proof.
