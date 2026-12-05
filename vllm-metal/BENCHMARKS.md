# vLLM-Metal benchmark results

Measured baselines for the script-managed vLLM-Metal server on Apple
Silicon. Current results are on the hardware pages, linked from the
[README](../README.md#results-by-hardware). The
qwen3.6, qwen3.8 and nemotron profiles left this runtime on 2026-10-12
(Splash serves both Qwen models on the M5 and passes the gate, Ollama MLX
serves nemotron faster); their records are in this file's git
history. `ornith1.5-35b-a3b-4bit` left on 2026-11-16 (Splash serves
Ornith 1.5 35B at 30.72 sessions/h against its 9.15), and so did
`gemma4-31b-4bit` (1.89 sessions/h; Gemma 4 stays on the M5 as Ollama's
interactive 26B-A4B MLX profile) and `mimo-v2.6-9b-4bit` (both tool calls
failed); their records are in this file's git history.

The AuditBench v1 sections below (operating-point, conversation and
replay profiles) are
canonical under the finalized output-control prompt; each states its
plugin pin and cache condition. The other sections use the retired
vLLM-Metal bring-up harness or the earlier prompt. Do not combine those
legacy rates with canonical results.

## Apple M5 Max

Results on this hardware are on its page,
[Apple M5 Max, 128 GB](../docs/hardware/apple-m5-max-128gb.md).

## Audit conversation profile

The conversation profile (AuditBench protocol) is the production-shaped
workload: 32k evidence, a sequential 16-file tool chain resent in full
every turn, findings-ledger verdict at ~164k depth. All rows run at
their serving-default cache pins on the finalized control-free
fixture at plugin 0.29.0. Medians over
compliant samples; cached fraction from the engine's own counters.

| Profile | Cache pin | Compliant | Conversations/hour | Cached | Recall |
| -- | -- | -- | --: | --: | -- |
| `granite4.2-30b-4bit` (131k fixture) | APC on | no | -- | 0.525 | 2/9 files |

Findings:

- granite stopped after one or two of its 131k fixture's nine files in
  both samples: not a conversation server on this host.

## Audit replay profile: M5 Max

Canonical replay runs (AuditBench protocol) at the serving-default cache pins
(align APC on the hybrids), plugin 0.29.0, Dell brick at the 140 W contract,
dedicated server lifecycle per model. Replays/hour is never comparable to
conversations/hour: granite filled the forced 16,384-token verdict
(`finish_reason: length`). The server-comparable columns are the turn walls and
the verdict decode rate.

| Profile | Replays/h | Turn walls (16 turns) | Cached | Verdict decode at ~164k depth |
| -- | --: | -- | --: | -- |
| `granite4.2-30b-4bit` (131k fixture, 9 turns) | 0.95 | 58.8 s cold, 22.3 -> 38.9 s | 0.848 | 16,384 tok @ 4.7 tok/s (107k depth) |

- granite: 0.95 replays/h on the 9-turn 131k fixture; 92% of the
  3,783 s wall is the forced verdict at 4.7 tok/s.

## Apple M5 Max operating points

Host: MacBook Pro `Mac17,6`, Apple M5 Max, 40 GPU cores, 128 GB unified
memory, macOS 26.6.2 (25G83), on external power. Each table names its
plugin pin.

### granite -- AuditBench v1 canonical

Plugin 0.29.0, serving-default cache pins,
`max-num-seqs` 5, Dell brick at the 140 W contract, dedicated server
lifecycle per model (2026-09-21/22). Medians; the audit columns name
the best stream count.

| Profile | Cache pin | Context | KV pool | Prefill 32k/64k/128k tok/s | Decode 1/2/4 tok/s | audit_32k /h | audit_half /h | audit_deep /h | Near-context proof |
| -- | -- | --: | --: | --: | --: | --: | --: | --: | -- |
| `granite4.2-30b-4bit` | APC, util 0.91 | 131,072 | 331,584 | 558 / 446 / - | 30.8 / 55.6 / 88.6 | 31.0 @2x | 13.8 (65k) | 9.3 @1x (114.7k) | 2 x 122,876 in 753.08s |

- granite is decode bound: 31 audit_32k calls/h and single-digit deep
  calls/h.

### NVFP4 checkpoints do not load

`unsloth/Qwen3.8-27B-NVFP4` (revision 7d6f8d4d) failed engine init loudly
with an mlx-lm no newer than plugin 0.28.0's (0.31.3): `ValueError:
Received 937 parameters not in model` -- mlx-lm had no weight mapping for
NVFP4 block-scale safetensors of this architecture. The verdict transfers
to `nvidia/Qwen3.6-35B-A3B-NVFP4` (same quantization format), so no NVFP4
profile exists here and the Ollama registry remains the only NVFP4 path on
this host. Plugin 0.30.0's mlx-lm (`9e6acca`) still cannot load it, by
code reading on 2026-10-12: it maps compressed-tensors
`nvfp4-pack-quantized` checkpoints, but this one declares
`mixed-precision` (FP8 attention, `lm_head` and the last eight layers' MLP;
NVFP4 MLP elsewhere), which falls to the affine path, and its `qwen3_5`
model has no `weight_packed` mapping. Retest when the plugin's mlx-lm pin
maps that format.

### Candidate smoke verdicts

Five downloaded mlx-community candidates were smoke-tested (start, chat,
structured tool call, verified teardown) at plugin 0.3.0.dev20260819180958,
vLLM 0.27.1, mlx-lm 0.31.3, mlx-vlm 0.6.4, transformers 5.12.1:

- `gemma-4-31b-it-4bit` **passed**: pool 617,308 tokens at the computed
  budget, `gemma4` parsers produced a structured call, teardown clean. Its
  profile served until 2026-11-16.
- `Devstral-Small-2-24B` and `Devstral-2-123B` fail at engine init:
  mlx-vlm's tokenizer wrapper reads `.vocab`, which transformers v5's
  `MistralCommonBackend` does not expose (the conversions declare an
  unresolvable `tokenizer_class`, forcing that fallback). Confirmed
  unfixed at mlx-vlm 0.6.15 + transformers 5.15.1 by a snapshot-and-
  rollback venv experiment; vLLM's `--tokenizer-mode` cannot reach the
  selection. Retest on a plugin bump whose mlx-vlm drops the `.vocab`
  assumption.
- `NVIDIA-Nemotron-3.5-Lightning-30B-A3B-OptiQ-4bit` loaded (pool
  1,331,525 tokens) but the first forward killed the engine
  (`TypeError: string indices must be integers`) at the plugin/mlx-lm
  boundary. It served from plugin 0.29.0 until the profile was dropped
  on 2026-10-12.
- `gemma-4-12b-coder-fable5-composer2.5-4bit` is an incomplete artifact:
  every mlx-community gemma4-12B conversion (plain and OptiQ) lacks the
  processor files vLLM's gemma4 path requires; the 31B conversion has
  them. Needs a re-uploaded conversion, not a code bump.

Failing configs were removed per the fail-loudly convention; their
weights are no longer kept.

### TurboQuant KV compression (2026-09-04): measured, not adopted

q8_0 keys / q3_0 values (the plugin defaults) on the since-dropped
`qwen3.8-27b-4bit` profile at
plugin 0.28.0, cache-off, util 0.91. The capacity gain is real: the
paged pool grew 1,264,961 -> 3,177,028 tokens at the same budget
(packed SDPA page 1600 B/token vs 4096 fp16, engine-reported 2.56x),
with decode rates (31.3-32.6 / 60.8 / 94.7 tok/s at 1x/2x/4x) and
answer quality (temp-0 needle at ~10k depth, reasoning separation,
tool calls) at parity. Not adopted because cold prefill collapses and
keeps collapsing with depth -- 539 / 384 / 224 / 130 tok/s at
3.7k / 7.3k / 14.6k / 31.3k prompt tokens against the plain path's
flat ~570-600 -- and with NAX enabled a single cold prefill between
~15k and ~29k tokens hangs the engine permanently (the Metal command
buffer never completes; NAX on/off rates are identical at 14.6k, so
the packed path does not use the NAX kernels at all; NAX-off
completes). Prefill dominates audit cost and the plain pool already
holds 4.83x native, so the trade is strictly negative here. Retest on
a plugin release noting TurboQuant prefill performance or
NAX-compatible TurboQuant kernels: cold prefill ladder first
(2k-32k, NAX on), nothing deeper until it is flat and hang-free.

## Align-mode prefix caching gates, 2026-08-24 to 2026-09-27

Moved from README.md on 2026-12-05.

The history below was measured mostly on the qwen3.6, qwen3.8 and
nemotron profiles dropped from this runtime on 2026-10-12, whose confs and
BENCHMARKS.md tables are in git history, and on the ornith, gemma4 and
MiMo profiles dropped on 2026-11-16.

Correctness was gated on 2026-08-24 with divergent conversations sharing
a 15k-token prefix at temperature 0: cold compute and cache-hit compute
are byte-identical in both directions (prefix cached by A then reused by
divergent B, and the reverse), across server restarts, and across 32k and
262k max-len configs. The measured win on that prefix is time to first
token 4.09 s cold against 0.11 s hot (36x); agentic clients that resend
the whole conversation each step (opencode) get most of their
prefill back.

The opt-in was BLOCKED for serving and benchmarking: the
2026-08-24 decode smoke (plugin 0.3.0.dev20260819180958, vLLM 0.27.1)
found align-mode decode degrading deterministically with requests served
per process. A fresh APC server decodes 93.6/149.0/214.7 tok/s at 1/2/4
streams -- already ~21% under the cache-off control -- and decays to
65/88/149 within one three-sample family, to 26/45/82 after ~35
requests, roughly halving every ~20 requests. The curve reproduces
exactly on restart, does not recover without one, and is not thermal (a
cooled rerun on the same process continued from the degraded level).
The cache-off control is flat at 117/200/310 across the same cadence.
Root cause found upstream after this pin: PR #634 (merged 2026-08-21,
first in v0.3.0.dev20260821152549) replaced full recurrent-state-pool
copies on every update with an in-place Metal kernel. Correctness is
unaffected -- the gate above stands.

2026-08-26 retest at plugin v0.3.0.dev20260826100011 (same vLLM 0.27.1
and MLX 0.32.0): the decay is FIXED. APC-on decode held 101/171/257
then 99/167/255 tok/s (1/2/4) across two back-to-back smoke runs (~28
requests on one process) where the old pin had halved by ~20 requests.
The same-build cache-off control measured 119.6/202.0/316.1, matching
the historical control, so a flat align-mode cost of ~15-19% decode
remains -- the fix removed the decay, not the mode's price.

The pin was bumped to that build the same day and the gates re-ran on
the pinned venv: the divergent-conversation correctness gate re-passed
(byte-identical cold vs hit in both directions across a restart, TTFT
4.26 s cold vs 0.22 s hit on a ~10k shared prefix), the same-instant
pair probe passed 0/12, and capability-v1 passed on all three serving
profiles. qwen3.6 then served with APC ON by default (its conf pinned
VLLM_PREFIX_CACHING=1): for audit workloads that resend the whole
conversation each step, the warm-prefix TTFT win dominates the flat
decode cost. The cache-off canonical rates stay authoritative for
cache-off only; the APC operating point's own canonical run has since
been recorded in this file.

One standing caveat besides the block, true of align mode on every release
tested. Enabling align mode changes the
hybrid compute path itself: temp-0 outputs diverge from the cache-off
server starting at the first generated token (both variants are
internally deterministic and answered the factual probe correctly).
Because of it the cache-off and APC operating points each carry their
own canonical AuditBench run; never quote one
condition's rates for the other.

2026-09-03 re-gate at plugin 0.28.0 (the first stable release; upstream
renumbered the plugin after its vLLM core version and deleted the dev
channel; paired core vLLM 0.28.0, MLX 0.32.0 unchanged): decode smoke
flat with no per-request decay -- qwen3.8 APC 28.7/51.9/81.5 tok/s and
qwen3.6 APC 97.7/164.9/252.8 tok/s at 1/2/4 streams, both within ~2% of
the dev-pin figures. The divergent-conversation correctness gate
re-passed (byte-identical cold vs hit in both directions across a
restart, TTFT 4.2 s cold vs 0.26 s hit), the same-instant pair probe
passed 0/12, and capability-v1 passed on all three serving profiles.
Cold 32k prefill spot-checks (the NAX path) also measured within ~3%
of the canonical rows on all three profiles: qwen3.8 567-602 tok/s
(canonical 569.9), qwen3.6 2,814-2,979 (2,823.8), gemma4 342-366
(363.5); qwen3.8 additionally matched its 64k row at 445-461 (457.6).
The dev-pin canonical tables in BENCHMARKS.md therefore carry over
unchanged.

2026-09-18 re-gate at plugin 0.29.0 on a trial venv beside the fleet
venv (paired core vLLM 0.29.0, MLX 0.32.1, mlx-lm 2026-08-25,
transformers resolved to 5.17.0; the fleet pin then moved to 0.29.0, and
the canonical rows were 0.28.0 measurements until re-run):
decode smoke flat with no per-request decay --
qwen3.8 APC 29.2/51.8/82.2 tok/s and qwen3.6 APC 99.9/168.1/245.6 at
1/2/4 streams, within ~3% of the 0.28.0 figures; pools 603,469 and
1,326,140 (0.28.0: 611,156 and 1,324,084). The divergent-conversation
correctness gate re-passed (byte-identical cold vs hit in both
directions across a restart, TTFT 4.1-4.6 s cold vs 0.19-0.22 s hit),
the same-instant pair probe passed 0/12 on qwen3.8, qwen3.6 and
nemotron, and capability-v1 passed 8/8 on qwen3.8, qwen3.6, granite
and ornith (gemma4 fails json_schema in the same whitespace class as
on 0.28.0). Cold 32k prefill spot-checks ran 2-6% under the canonical
rows on qwen3.8 and declined across consecutive samples on qwen3.6; a
same-session A/B on the 0.28.0 venv showed the identical decline, so
that is host state, not the plugin. 0.29.0 loads the HF processor at
startup, which forced the qwen3.8 conf revision to the mlx-community
Hub fix 10c35caa (processor_config.json only, identical weights); the
uncensored orcarouter profile, which failed the same load with no Hub
fix available, was removed from the fleet. Nemotron-H served for the
first time.

2026-09-27 re-gate at plugin 0.30.0 (paired core vLLM 0.30.0, MLX 0.32.1,
mlx-lm `9e6acca`). Every profile starts. KV and Gated DeltaNet state now
share one cache, so the align-APC figures halve (qwen3.6 and ornith
21,039 and 21,038, qwen3.8 66,838, MiMo 33,200 B/token), and the engine
labels the pool `CPU KV cache size`. qwen3.8, bound by the 0.91 cap,
doubles its pool to 1,243,838 tokens (4.74x of 262,144; 0.29.0: 603,469).
The others hold their five full sequences as before: qwen3.6 and ornith
1,403,241, MiMo 1,376,386, nemotron 1,621,259; gemma4 617,308 and granite
331,584 at the cap. The align-APC cold-vs-hit gate passed across a
restart on qwen3.6, qwen3.8, MiMo and ornith.
