# Apple M5 Max, 128 GB

Measured on a MacBook Pro (`Mac17,6`) with the M5 Max, 40 GPU cores and
128 GB of unified memory, macOS 27.0.1. Weights, KV cache and the
operating system share the memory, so the largest models need a memory cap.

The tables are rendered from
[apple-m5-max-128gb.json](apple-m5-max-128gb.json), which
`make results-import` fills from the retained harness JSON; never edit a
table by hand. Collapsed sections hold each table's long columns.

## Which profile for which use

Fixed rules over the ranked rows below, not picks by hand. Many agents
takes the highest rate at each row's best stream count, one agent the
highest rate at one stream (what a single opencode session gets), and the
best audit score the highest OWASP vuln score, a tie broken by the
one-stream rate. A rate pick names the rows whose measured range reaches
its own.

<!-- results:picks -->

- **Many agents in parallel:** `qwen4-35b-a3b` (Splash), 76.86 sessions/h at 4
  streams.
- **One agent at a time, fastest:** `qwen4-35b-a3b` (Splash), 61.44 sessions/h
  at one stream.
- **One agent at a time, best audit score:** `qwen3.8-flash-next-iq3s`
  (Splash), +0.79 [+0.44, +0.94], 29.71 sessions/h at one stream; same score:
  `qwen3.8-27b-splash` (LM Studio), `inkling-2-mini` (Splash).

<!-- /results:picks -->

## Audit ranking

The [AuditBench v3](https://github.com/tuminoid/llm-audit-bench) `session`
profile at each conf's declared sampling: tool steps from 32k evidence, 16
at 262,144 and above and 9 at 131,072, then a report at depth. The harness
climbs 1, 2, 4 and 8 streams while each rung completes every session and
gains 10%.

- A row ranks when it passes Capability Check v3 and publishes a stream
  count whose sessions all completed. `=n` marks a row whose measured
  range reaches the row above it.
- Sessions/h is the median at that stream count, Range the lowest and
  highest of its two or three samples, 1x the median at one stream.
- The vuln score is the Capability Check's audit aptitude: true-positive
  minus false-positive rate on 28 OWASP BenchmarkPython cases (+1 perfect,
  0 chance), with its 95% interval of about +-0.3. It never ranks.
- A row's model, quantization and runtime are measured together: rows
  compare deployments, not runtimes, and a MoE or hybrid row is not
  comparable with a dense one.

<!-- results:audit -->

| # | Profile | Runtime | Tier | Sessions/h | Range | 1x | Vuln score [95% CI] | Measured |
| --: | -- | -- | -- | --: | -- | --: | -- | -- |
| 1 | `qwen4-35b-a3b` | Splash | MoE | 76.86 @4x | 76.10-77.62 | 61.44 | +0.50 [+0.15, +0.73] | 2026-12-04 |
| 2 | `ornith1.5-35b-a3b` | Splash | MoE | 38.55 @1x | 36.71-40.39 | 38.55 | +0.43 [+0.06, +0.69] | 2026-12-04 |
| 3 | `nemotron-3.5-lightning-30b-mlx` | Ollama | hybrid MoE | 32.07 @1x | 31.14-33.00 | 32.07 | +0.43 [+0.08, +0.67] | 2026-12-02 |
| 4 | `qwen3.8-flash-next-iq3s` | Splash | MoE | 29.71 @1x | 29.06-30.37 | 29.71 | +0.79 [+0.44, +0.94] | 2026-12-04 |
| =4 | `inkling-2-mini` | Splash | MoE | 29.40 @2x | 28.67-30.12 | 25.75 | +0.79 [+0.44, +0.94] | 2026-12-04 |
| 6 | `clover-35b-a3b` | Kapitsa | MoE | 27.58 @1x | 26.03-27.60 | 27.58 | +0.36 [+0.00, +0.62] | 2026-11-15 |
| =6 | `qwen3.6-35b-a3b` | Splash | MoE | 26.10 @1x | 24.76-26.73 | 26.10 | +0.36 [+0.02, +0.60] | 2026-12-04 |
| 8 | `flint-gguf` | Splash | MoE | 22.57 @1x | 21.21-23.92 | 22.57 | +0.36 [-0.01, +0.64] | 2026-12-04 |
| 9 | `muse-glimmer-30b-mlx` | Ollama | dense | 19.93 @1x | 16.76-20.93 | 19.93 | +0.71 [+0.36, +0.89] | 2026-12-02 |
| =9 | `qwen3.6-35b-a3b-splash` | LM Studio | MoE | 19.59 @1x | 19.41-20.94 | 19.59 | +0.43 [+0.08, +0.67] | 2026-11-25 |
| 11 | `nemotron-3.5-super-mlx` | Ollama | hybrid MoE | 11.86 @1x | 10.87-12.54 | 11.86 | +0.57 [+0.20, +0.80] | 2026-12-02 |
| =11 | `qwen3.8-27b` | Splash | dense | 11.77 @2x | 11.60-11.91 | 10.24 | +0.64 [+0.28, +0.84] | 2026-12-04 |
| 13 | `bonsai2.5-27b-pq2` | Splash | dense | 10.73 @2x | 10.03-11.43 | 9.51 | +0.71 [+0.37, +0.88] | 2026-12-04 |
| 14 | `qwen3.8-27b-splash` | LM Studio | dense | 9.42 @1x | 9.18-9.43 | 9.42 | +0.79 [+0.44, +0.94] | 2026-11-25 |
| =14 | `nemotron-3.5-bolt-74b-a9b-q3kxl` | Ollama | hybrid MoE | 9.41 @1x | 8.57-9.46 | 9.41 | +0.21 [-0.15, +0.53] | 2026-12-02 |
| 16 | `mimo-v2.6-flash-q2ks` | Ollama | MoE | 5.38 @1x | 5.33-5.44 | 5.38 | +0.43 [+0.08, +0.67] | 2026-12-03 |
| 17 | `granite4.2-30b-4bit` | vLLM-Metal | hybrid MoE | 2.94 @2x | 2.75-3.14 | 2.62 | +0.57 [+0.21, +0.79] | 2026-11-25 |

Not ranked:

| Profile | Runtime | Sessions/h | Why |
| -- | -- | --: | -- |
| `qwen3.6-35b-a3b-mlx` | LM Studio | 16.05 @1x | not publishable (noncanonical_settings) |
| `qwen3.8-27b-mlx` | LM Studio | -- | Capability Check failed (clean_rate) |
| `ornith1.5-122b` | Splash | 11.87 @1x | Capability Check failed (clean_rate) |

<details>
<summary>Model, operating point and completed sessions</summary>

| Profile | Model | Engine | Context | Slots | KV pool | Complete |
| -- | -- | -- | --: | --: | --: | -- |
| `qwen4-35b-a3b` | `unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_M` | Splash | 1,048,576 | 4 | 3,719,168 | 1x 3/3, 2x 6/6, 4x 8/8 |
| `ornith1.5-35b-a3b` | `ornith-ai/Ornith-1.5-35B-A3B-MLX-4bit` | Splash | 262,144 | 4 | 4,472,832 | 1x 2/2, 2x 6/6 |
| `nemotron-3.5-lightning-30b-mlx` | `nemotron-3.5-lightning:30b-a3b-mlx` | MLX | 262,144 | 1 | 262,144 allocated | 2/2 |
| `qwen3.8-flash-next-iq3s` | `ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF:IQ3_S` | Splash | 262,144 | 4 | 3,293,184 | 1x 2/2, 2x 6/6 |
| `inkling-2-mini` | `unsloth/Inkling-2-Mini-GGUF:UD-Q4_K_M` | Splash | 262,144 | 4 | 2,859,872 | 1x 2/2, 2x 4/4, 4x 12/12 |
| `clover-35b-a3b` | `clover-35b-a3b` | Kapitsa, Metal | 262,144 | 4 | 4,367,951 | 1x 3/3, 2x 6/6 |
| `qwen3.6-35b-a3b` | `mlx-community/Qwen3.6-35B-A3B-4bit` | Splash | 262,144 | 4 | 4,382,720 | 1x 3/3, 2x 5/6 |
| `flint-gguf` | `unsloth/flint-GGUF:UD-Q4_K_XL` | Splash | 262,144 | 4 | 2,810,272 | 1x 2/2, 2x 5/6 |
| `muse-glimmer-30b-mlx` | `muse-glimmer:30b-mlx` | MLX | 131,072 | 1 | 131,072 allocated | 3/3 |
| `qwen3.6-35b-a3b-splash` | `qwen3.6-35b-a3b-splash` | Splash | 262,144 | 1 | 262,144 | 3/3 |
| `nemotron-3.5-super-mlx` | `nemotron-3.5-super:120b-a12b-nvfp4` | MLX | 524,288 | 1 | 524,288 allocated | 3/3 |
| `qwen3.8-27b` | `mlx-community/Qwen3.8-27B-4bit` | Splash | 262,144 | 4 | 1,425,408 | 1x 2/2, 2x 6/6, 4x 12/12 |
| `bonsai2.5-27b-pq2` | `prism-ml/Ternary-Bonsai-2.5-27B-GGUF:PQ2_0` | Splash | 262,144 | 4 | 1,683,456 | 1x 3/3, 2x 4/4, 4x 8/8 |
| `qwen3.8-27b-splash` | `qwen3.8-27b-splash` | Splash | 262,144 | 1 | 262,144 | 3/3 |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | `nemotron-3.5-bolt:74b-a9b-q3kxl` | llama.cpp | 262,144 | 1 | 262,144 allocated | 3/3 |
| `mimo-v2.6-flash-q2ks` | `mimo-v2.6-flash:q2_k_s` | llama.cpp | 262,144 | 1 | 262,144 allocated | 2/2 |
| `granite4.2-30b-4bit` | `granite-4.2-30b-mlx` | vLLM, MLX | 131,072 | 5 | 331,584 | 1x 2/2, 2x 4/4 |
| `qwen3.6-35b-a3b-mlx` | `qwen3.6-35b-a3b-mlx` | MLX | 262,144 | 4 | 1,048,576 | 1x 2/2, 2x 3/4 |
| `ornith1.5-122b` | `ornith-ai/Ornith-1.5-122B-MLX-4bit` | Splash | 262,144 | 4 | 1,974,272 | 1x 2/2, 2x 4/4 |

</details>

<details>
<summary>Rates at one stream</summary>

| Profile | Out tok/session | Prefill tok/s | Report decode tok/s | pp512 / tg128 |
| -- | --: | --: | --: | -- |
| `qwen4-35b-a3b` | 3,395 | 4,098.6 | 184.4 | 3,877 / 250.8 |
| `ornith1.5-35b-a3b` | 6,552 | 2,587.7 | 191.3 | 6,464 / 333.1 |
| `nemotron-3.5-lightning-30b-mlx` | 5,840 | 2,345.9 | 129.1 | 3,433 / 178.0 |
| `qwen3.8-flash-next-iq3s` | 5,160 | 2,018.5 | 123.4 | 2,082 / 236.6 |
| `inkling-2-mini` | 5,043 | 1,739.5 | 96.8 | 2,991 / 149.8 |
| `clover-35b-a3b` | 3,900 | 1,787.1 | 84.4 | -- |
| `qwen3.6-35b-a3b` | 6,084 | 2,473.9 | 279.7 | 6,518 / 474.8 |
| `flint-gguf` | 12,545 | 1,934.5 | 165.3 | 5,232 / 306.1 |
| `muse-glimmer-30b-mlx` | 1,655 | 687.6 | 46.7 | -- |
| `qwen3.6-35b-a3b-splash` | 5,552 | -- | 196.2 | 3,784 / 411.5 |
| `nemotron-3.5-super-mlx` | 6,890 | 930.2 | 44.3 | -- |
| `qwen3.8-27b` | 8,342 | 716.4 | 63.4 | 1,459 / 149.8 |
| `bonsai2.5-27b-pq2` | 8,670 | 619.2 | 77.7 | 1,018 / 209.2 |
| `qwen3.8-27b-splash` | 3,967 | -- | 56.3 | -- |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | 5,706 | 707.4 | 32.3 | -- |
| `mimo-v2.6-flash-q2ks` | 3,663 | 316.0 | 23.5 | -- |
| `granite4.2-30b-4bit` | 14,529 | 351.5 | 10.8 | 856 / 30.7 |
| `qwen3.6-35b-a3b-mlx` | 4,440 | -- | 71.6 | 2,754 / 148.8 |
| `ornith1.5-122b` | 6,254 | 744.2 | 73.5 | 1,807 / 170.1 |

</details>

<details>
<summary>Session JSON per row</summary>

| Profile | Session JSON |
| -- | -- |
| `qwen4-35b-a3b` | `20261204T101408.437085+0000_splash_qwen4-35b-a3b_session.json` |
| `ornith1.5-35b-a3b` | `20261204T110528.624418+0000_splash_ornith1-5-35b-a3b_session.json` |
| `nemotron-3.5-lightning-30b-mlx` | `20261202T112105.520949+0000_ollama_nemotron-3-5-lightning-30b-mlx_session.json` |
| `qwen3.8-flash-next-iq3s` | `20261204T133049.076728+0000_splash_qwen3-8-flash-next-iq3s_session.json` |
| `inkling-2-mini` | `20261204T114811.380690+0000_splash_inkling-2-mini_session.json` |
| `clover-35b-a3b` | `20261115T155501.941627+0000_kapitsa_clover-35b-a3b_session.json` |
| `qwen3.6-35b-a3b` | `20261204T141146.417715+0000_splash_qwen3-6-35b-a3b_session.json` |
| `flint-gguf` | `20261204T145910.779162+0000_splash_flint-gguf_session.json` |
| `muse-glimmer-30b-mlx` | `20261202T102421.905245+0000_ollama_muse-glimmer-30b-mlx_session.json` |
| `qwen3.6-35b-a3b-splash` | `20261125T051059.051941+0000_lmstudio_qwen3-6-35b-a3b-splash_session.json` |
| `nemotron-3.5-super-mlx` | `20261202T133108.902823+0000_ollama_nemotron-3-5-super-mlx_session.json` |
| `qwen3.8-27b` | `20261204T161926.594750+0000_splash_qwen3-8-27b_session.json` |
| `bonsai2.5-27b-pq2` | `20261204T193346.842407+0000_splash_bonsai2-5-27b-pq2_session.json` |
| `qwen3.8-27b-splash` | `20261125T054544.743268+0000_lmstudio_qwen3-8-27b-splash_session.json` |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | `20261202T171053.384369+0000_ollama_nemotron-3-5-bolt-74b-a9b-q3kxl_session.json` |
| `mimo-v2.6-flash-q2ks` | `20261203T114800.576260+0000_ollama_mimo-v2-6-flash-q2ks_session.json` |
| `granite4.2-30b-4bit` | `20261125T021927.129766+0000_vllm-metal_granite4-2-30b-4bit_session.json` |
| `qwen3.6-35b-a3b-mlx` | `20261125T013213.017922+0000_lmstudio_qwen3-6-35b-a3b-mlx_session.json` |
| `ornith1.5-122b` | `20261031T125002.145677+0000_splash_ornith1-5-122b_session.json` |

</details>

<!-- /results:audit -->

- Ollama's MLX profiles run on the MLX runner, which serializes requests
  to one slot. `nemotron-3.5-super-mlx` (Super VL 120B-A12B, NVFP4) leaves
  about 14 GiB available at 524,288.
- `ornith1.5-35b-a3b` decodes with the Qwen3.6-35B-A3B DFlash2 draft, a
  structural twin; `qwen4-35b-a3b` and `inkling-2-mini` with their own.
  Qwen4's template thinks adaptively: most tool steps stream no reasoning.
- `clover-35b-a3b` decodes self-speculatively on Kapitsa.
- The two `qwen3.8-27b` rows serve one MLX 4-bit model: LM Studio's Splash
  engine one request at a time, native Splash with four slots.
- ds4 serves `qwen3.8-flash-next` for interactive use (below).
- LM Studio `qwen3.6-35b-a3b-mlx` passes the Capability Check, but its MLX
  engine needs the protocol's off-by-one token allowance, so its runs are
  noncanonical by design.

Runs, by runtime: Splash 1.7.6 on 2026-12-04/05 (Ornith 1.5 122B's session
2026-10-31 on Splash 1.5.0), Ollama 0.40.19 on 2026-12-02/03, LM Studio
0.4.25+1 (Splash engine 1.3.0, mlx-llm 1.14.0) and vLLM-Metal 0.31.0 on
2026-11-24/25, ds4 `0aaea5a` on 2026-11-24/26 (`glm5.3-flash-q2` with
`ds4/glm-tool-args.patch`), Kapitsa 0.2.36 on 2026-11-15/16. Harness:
llm-audit-bench 3.1.0 for the Splash and Ollama rows, 3.0.0 for the
others, and 2.5.0 for Kapitsa, whose session code 3.0.0 ships unchanged.

## Interactive profiles

Served for interactive agentic sessions, never ranked for audits. ds4's
decode measurements are in [ds4/BENCHMARKS.md](../../ds4/BENCHMARKS.md).

<!-- results:interactive -->

| Profile | Runtime | Tier | Sessions/h by streams | Measured |
| -- | -- | -- | -- | -- |
| `glm5.3-flash-q2` | ds4 | MoE | 1x 4.86 | 2026-11-26 |
| `qwen3.8-flash-next-q4` | ds4 | MoE | 1x 9.57 | 2026-11-24 |
| `gemma4-26b-mlx` | Ollama | MoE | 1x 24.02 | 2026-12-02 |

<details>
<summary>Model, operating point and completed sessions</summary>

| Profile | Model | Engine | Context | Slots | KV pool | Complete |
| -- | -- | -- | --: | --: | --: | -- |
| `glm5.3-flash-q2` | `glm-5.3-flash` | ds4, Metal | 262,144 | 1 | 262,144 | 2/2 |
| `qwen3.8-flash-next-q4` | `qwen3.8-flash-next` | ds4, Metal | 524,288 | 1 | 524,288 | 3/3 |
| `gemma4-26b-mlx` | `gemma4:26b-nvfp4` | MLX | 262,144 | 1 | 262,144 allocated | 3/3 |

</details>

<details>
<summary>Rates at one stream</summary>

| Profile | Out tok/session | Prefill tok/s | Report decode tok/s | pp512 / tg128 |
| -- | --: | --: | --: | -- |
| `glm5.3-flash-q2` | 2,558 | 365.6 | 26.9 | 352 / 35.1 |
| `qwen3.8-flash-next-q4` | 5,896 | 1,265.0 | 62.7 | -- |
| `gemma4-26b-mlx` | 2,168 | 1,705.0 | 34.0 | -- |

</details>

<details>
<summary>Session JSON per row</summary>

| Profile | Session JSON |
| -- | -- |
| `glm5.3-flash-q2` | `20261126T215646.522189+0000_ds4_glm5-3-flash-q2_session.json` |
| `qwen3.8-flash-next-q4` | `20261124T205128.945378+0000_ds4_qwen3-8-flash-next-q4_session.json` |
| `gemma4-26b-mlx` | `20261202T120240.585259+0000_ollama_gemma4-26b-mlx_session.json` |

</details>

<!-- /results:interactive -->

- `qwen3.8-flash-next-q4` on ds4 runs at 524,288 (YaRN); 76-81% of each
  session's prompt tokens come from cache, against about 90% on Splash,
  because ds4 cannot rewind its live state to a shared prefix.
- ds4 `deepseek-v4-flash-q2` and `deepseek-v4.1-flash-q2` have no
  session; their capability rows are below.

## Capability Check

[Capability Check v3](https://github.com/tuminoid/llm-audit-bench) on the
runtimes and dates above; the runbook is
[CAPABILITIES.md](../../CAPABILITIES.md). Exceptions lists every result
other than a plain pass; an audit row's score is in the ranking. Every
row's live model identity matched its config's pin.

<!-- results:capability -->

| Runtime | Profile | Compatibility | Clean samples | Exceptions | Audit aptitude |
| -- | -- | -- | -- | -- | -- |
| Kapitsa | `clover-35b-a3b` | passed | 34 of 36; fitness 8 of 8 | schema unsupported (refused) | sound 8 of 8 |
| LM Studio | `qwen3.6-35b-a3b-splash` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| LM Studio | `qwen3.8-27b-splash` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Ollama | `mimo-v2.6-flash-q2ks` | passed | 33 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Ollama | `muse-glimmer-30b-mlx` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Ollama | `nemotron-3.5-bolt-74b-a9b-q3kxl` | passed | 33 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Ollama | `nemotron-3.5-lightning-30b-mlx` | passed | 34 of 36; fitness 8 of 8 | none | sound 6 of 8 |
| Ollama | `nemotron-3.5-super-mlx` | passed | 35 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `bonsai2.5-27b-pq2` | passed | 35 of 36; fitness 7 of 8 | none | sound 7 of 7 |
| Splash | `flint-gguf` | passed | 35 of 36; fitness 7 of 8 | thinking off untested; schema whitespace_runaway (broken) | sound 6 of 7 |
| Splash | `inkling-2-mini` | passed | 36 of 36; fitness 8 of 8 | thinking off untested | sound 8 of 8 |
| Splash | `ornith1.5-35b-a3b` | passed | 34 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `qwen3.6-35b-a3b` | passed | 35 of 36; fitness 8 of 8 | none | sound 7 of 8 |
| Splash | `qwen3.8-27b` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `qwen3.8-flash-next-iq3s` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `qwen4-35b-a3b` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| vLLM-Metal | `granite4.2-30b-4bit` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| LM Studio | `qwen3.6-35b-a3b-mlx` | passed | 36 of 36; fitness 8 of 8 | thinking off untested; schema ignored (broken) | sound 8 of 8 |
| LM Studio | `qwen3.8-27b-mlx` | failed (clean_rate) | 24 of 31; fitness 7 of 8 | thinking off untested; schema ignored (broken) | not scored |
| Splash | `ornith1.5-122b` | failed (clean_rate) | 16 of 20; fitness 8 of 8 | none | not scored |
| ds4 | `glm5.3-flash-q2` | passed | 33 of 36; fitness 7 of 8 | schema ignored (broken) | +0.64 [+0.28, +0.84]; sound 7 of 7 |
| ds4 | `qwen3.8-flash-next-q4` | passed | 36 of 36; fitness 8 of 8 | schema ignored (broken) | +0.86 [+0.52, +0.98]; sound 8 of 8 |
| Ollama | `gemma4-26b-mlx` | passed | 36 of 36; fitness 8 of 8 | schema whitespace_runaway (broken) | +0.64 [+0.28, +0.85]; sound 8 of 8 |
| ds4 | `deepseek-v4-flash-q2` | passed | 33 of 36; fitness 7 of 8 | schema ignored (broken) | +0.71 [+0.36, +0.89]; sound 6 of 7 |
| ds4 | `deepseek-v4.1-flash-q2` | passed | 34 of 36; fitness 8 of 8 | schema ignored (broken) | +0.71 [+0.36, +0.89]; sound 8 of 8 |

<details>
<summary>Campaign, identity and capability JSON per row</summary>

| Profile | Campaign | Model identity | Measured | Capability JSON |
| -- | -- | -- | -- | -- |
| `clover-35b-a3b` | yes | `4b0402b65e52` | 2026-11-19 | `20261119T160555.416930+0000_kapitsa_clover-35b-a3b.json` |
| `qwen3.6-35b-a3b-splash` | yes | `0f4714b2db37` | 2026-11-25 | `20261125T051058.649609+0000_lmstudio_qwen3-6-35b-a3b-splash.json` |
| `qwen3.8-27b-splash` | yes | `9d27070b71f7` | 2026-11-25 | `20261125T054544.352552+0000_lmstudio_qwen3-8-27b-splash.json` |
| `mimo-v2.6-flash-q2ks` | yes | `aecb7b7e21a4` | 2026-12-03 | `20261203T114741.830629+0000_ollama_mimo-v2-6-flash-q2ks.json` |
| `muse-glimmer-30b-mlx` | yes | `015fa21845be` | 2026-12-02 | `20261202T102416.295438+0000_ollama_muse-glimmer-30b-mlx.json` |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | yes | `bdeed349c1c2` | 2026-12-02 | `20261202T171047.962888+0000_ollama_nemotron-3-5-bolt-74b-a9b-q3kxl.json` |
| `nemotron-3.5-lightning-30b-mlx` | yes | `d1e17d7dabac` | 2026-12-02 | `20261202T112059.916295+0000_ollama_nemotron-3-5-lightning-30b-mlx.json` |
| `nemotron-3.5-super-mlx` | yes | `aba4cee1e75e` | 2026-12-03 | `20261203T134952.273592+0000_ollama_nemotron-3-5-super-mlx.json` |
| `bonsai2.5-27b-pq2` | yes | `28a7093cc25b` | 2026-12-04 | `20261204T193330.510812+0000_splash_bonsai2-5-27b-pq2.json` |
| `flint-gguf` | yes | `20468edfc38a` | 2026-12-04 | `20261204T145849.238382+0000_splash_flint-gguf.json` |
| `inkling-2-mini` | yes | `8078d149286e` | 2026-12-04 | `20261204T114754.040284+0000_splash_inkling-2-mini.json` |
| `ornith1.5-35b-a3b` | yes | `19504d912fa8` | 2026-12-04 | `20261204T110509.950775+0000_splash_ornith1-5-35b-a3b.json` |
| `qwen3.6-35b-a3b` | yes | `38740b847e4c` | 2026-12-04 | `20261204T141122.845453+0000_splash_qwen3-6-35b-a3b.json` |
| `qwen3.8-27b` | yes | `10c35caafbb8` | 2026-12-04 | `20261204T161854.104620+0000_splash_qwen3-8-27b.json` |
| `qwen3.8-flash-next-iq3s` | yes | `ed59f92082b1` | 2026-12-04 | `20261204T132943.508908+0000_splash_qwen3-8-flash-next-iq3s.json` |
| `qwen4-35b-a3b` | yes | `85a51187d937` | 2026-12-04 | `20261204T101339.246460+0000_splash_qwen4-35b-a3b.json` |
| `granite4.2-30b-4bit` | yes | `d3f143b44006` | 2026-11-19 | `20261119T175225.897910+0000_vllm-metal_granite4-2-30b-4bit.json` |
| `qwen3.6-35b-a3b-mlx` | yes | `38740b847e4c` | 2026-11-20 | `20261120T170233.333159+0000_lmstudio_qwen3-6-35b-a3b-mlx.json` |
| `qwen3.8-27b-mlx` | yes | `10c35caafbb8` | 2026-11-20 | `20261120T185445.662511+0000_lmstudio_qwen3-8-27b-mlx.json` |
| `ornith1.5-122b` | yes | `06a57aba4fba` | 2026-12-05 | `20261205T004847.856774+0000_splash_ornith1-5-122b.json` |
| `glm5.3-flash-q2` | yes | `b2fa29d7a6b4` | 2026-11-26 | `20261126T215646.241610+0000_ds4_glm5-3-flash-q2.json` |
| `qwen3.8-flash-next-q4` | yes | `d600fe1a43d2` | 2026-11-19 | `20261119T225509.672284+0000_ds4_qwen3-8-flash-next-q4.json` |
| `gemma4-26b-mlx` | yes | `f60799545325` | 2026-12-02 | `20261202T120235.908969+0000_ollama_gemma4-26b-mlx.json` |
| `deepseek-v4-flash-q2` | no | `f71f23d552d6` | 2026-11-20 | `20261120T201931.719098+0000_ds4_deepseek-v4-flash-q2.json` |
| `deepseek-v4.1-flash-q2` | no | `9dcee51692e6` | 2026-11-22 | `20261122T023508.810868+0000_ds4_deepseek-v4-1-flash-q2.json` |

</details>

<!-- /results:capability -->

- Splash `ornith1.5-122b` fails on clean rate: four vulnerability answers
  wrap or revise the JSON verdict in prose, past the floor, which stops
  the check after 12 of 28 cases. Its 35B sibling passes.
- LM Studio `qwen3.8-27b-mlx` fails on clean rate: mlx-llm 1.14.0 crashed
  on a Metal resource limit with four requests in flight.
- ds4 `glm5.3-flash-q2` passes with the repository's GLM tool-argument
  patch; unpatched ds4 returns every argument as a JSON string (see
  [ds4/BENCHMARKS.md](../../ds4/BENCHMARKS.md#capability-check-v3)).
- Schema enforcement never gates; ds4 has no `response_format`.
