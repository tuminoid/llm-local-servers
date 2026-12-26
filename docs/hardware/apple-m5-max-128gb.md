# Apple M5 Max, 128 GB

Measured on a MacBook Pro (`Mac17,6`) with the M5 Max, 40 GPU cores and
128 GB of unified memory, macOS 27.2.1. Weights, KV cache and the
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

- **Many agents in parallel:** `qwen3.6-35b-a3b` (Splash), 76.33 sessions/h at
  4 streams; within its measured range: `swift-qwen4-35b-a3b` (Splash).
- **One agent at a time, fastest:** `swift-inkling-2-mini` (Splash), 45.42
  sessions/h at one stream; within its measured range: `swift-qwen4-35b-a3b`
  (Splash).
- **One agent at a time, best audit score:** `muse-glimmer-1.5-30b` (Splash),
  +0.86 [+0.52, +0.98], 16.23 sessions/h at one stream.

<!-- /results:picks -->

## Audit ranking

The [AuditBench v4](https://github.com/tuminoid/llm-audit-bench) `session`
profile at each conf's declared sampling: a 52k opening, ten 2k evidence
files read through tool calls, then a report the model writes at depth,
every call capped at a quarter of the context. Each batch drains a queue
of at least four sessions. The harness climbs 1, 2, 4 and 8 streams while
at least 3/4 of a rung's sessions complete and it gains 10%.

- A row ranks when it passes Capability Check v3 and publishes a stream
  count at which at least 3/4 of the sessions completed. Sessions/h counts
  completed sessions only. `=n` marks a row whose measured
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
| 1 | `qwen3.6-35b-a3b` | Splash 1.8.0 | MoE | 76.33 @4x | 69.44-76.62 | 39.24 | +0.36 [+0.02, +0.60] | 2026-12-10 |
| =1 | `swift-qwen4-35b-a3b` | Splash 1.9.1 | MoE | 75.01 @4x | 73.62-82.58 | 39.36 | +0.57 [+0.20, +0.80] | 2026-12-23 |
| 3 | `swift-inkling-2-mini` | Splash 1.9.1 | MoE | 67.10 @4x | 65.37-68.83 | 45.42 | +0.79 [+0.44, +0.94] | 2026-12-23 |
| 4 | `qwen4-35b-a3b` | Splash 1.9.1 | MoE | 60.23 @4x | 57.96-62.51 | 36.28 | +0.50 [+0.15, +0.73] | 2026-12-22 |
| 5 | `inkling-2-mini` | Splash 1.9.1 | MoE | 42.91 @4x | 38.22-44.10 | 26.43 | +0.79 [+0.44, +0.94] | 2026-12-23 |
| 6 | `qwen3.8-flash-next-iq3s` | Splash 1.9.1 | MoE | 35.03 @4x | 34.09-35.96 | 17.55 | +0.79 [+0.44, +0.94] | 2026-12-22 |
| 7 | `flint-gguf` | Splash 1.8.0 | MoE | 32.43 @2x | 29.23-33.77 | 23.97 | +0.36 [-0.01, +0.64] | 2026-12-10 |
| =7 | `ornith1.5-35b-a3b` | Splash 1.8.0 | MoE | 29.79 @2x | 28.77-32.35 | 28.99 | +0.64 [+0.28, +0.84] | 2026-12-10 |
| =7 | `clover-35b-a3b` | Kapitsa 0.2.45 | MoE | 29.10 @2x | 14.68-37.32 | 23.05 | +0.36 [+0.00, +0.62] | 2026-12-25 |
| =7 | `muse-glimmer-1.5-30b` | Splash 1.9.1 | dense | 24.54 @4x | 23.39-25.70 | 16.23 | +0.86 [+0.52, +0.98] | 2026-12-22 |
| =7 | `nemotron-3.5-lightning-30b-mlx` | Ollama 0.40.19 | hybrid MoE | 23.69 @1x | 3.75-29.02 | 23.69 | +0.43 [+0.08, +0.67] | 2026-12-11 |
| =7 | `qwen3.8-27b` | Splash 1.8.0 | dense | 11.49 @4x | 10.98-11.59 | 7.68 | +0.64 [+0.28, +0.84] | 2026-12-10 |
| =7 | `bonsai2.5-27b-pq2` | Splash 1.8.0 | dense | 11.14 @2x | 10.58-12.31 | 10.29 | +0.43 [+0.06, +0.69] | 2026-12-11 |
| 14 | `nemotron-3.5-super-mlx` | Ollama 0.40.19 | hybrid MoE | 9.67 @1x | 9.06-10.29 | 9.67 | +0.57 [+0.20, +0.80] | 2026-12-11 |
| 15 | `nemotron-3.5-bolt-74b-a9b-q3kxl` | Ollama 0.40.19 | hybrid MoE | 6.95 @1x | 5.89-8.00 | 6.95 | +0.21 [-0.15, +0.53] | 2026-12-11 |

<details>
<summary>Model, operating point and completed sessions</summary>

| Profile | Model | Engine | Context | Slots | KV pool | Complete |
| -- | -- | -- | --: | --: | --: | -- |
| `qwen3.6-35b-a3b` | `mlx-community/Qwen3.6-35B-A3B-4bit` | Splash | 262,144 | 4 | 4,382,720 | 1x 6/8, 2x 12/12, 4x 12/12 |
| `swift-qwen4-35b-a3b` | `ukisai/Swift-Qwen4-35B-A3B-GGUF:Q4_K_M` | Splash | 929,792 | 4 | 3,751,936 | 1x 7/8, 2x 8/8, 4x 12/12 |
| `swift-inkling-2-mini` | `ukisai/Swift-Inkling-2-Mini-GGUF:Q4_K_M` | Splash | 262,144 | 4 | 2,790,240 | 1x 8/8, 2x 11/12, 4x 8/8 |
| `qwen4-35b-a3b` | `unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_M` | Splash | 929,792 | 4 | 3,751,936 | 1x 12/12, 2x 12/12, 4x 8/8 |
| `inkling-2-mini` | `unsloth/Inkling-2-Mini-GGUF:UD-Q4_K_M` | Splash | 262,144 | 4 | 2,872,160 | 1x 11/12, 2x 10/12, 4x 12/12 |
| `qwen3.8-flash-next-iq3s` | `ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF:IQ3_S` | Splash | 262,144 | 4 | 3,325,952 | 1x 12/12, 2x 8/8, 4x 8/8 |
| `flint-gguf` | `unsloth/flint-GGUF:UD-Q4_K_XL` | Splash | 262,144 | 4 | 2,810,272 | 1x 12/12, 2x 12/12, 4x 12/12 |
| `ornith1.5-35b-a3b` | `ornith-ai/Ornith-1.5-35B-A3B-MLX-4bit` | Splash | 262,144 | 4 | 4,472,832 | 1x 8/8, 2x 12/12 |
| `clover-35b-a3b` | `clover-35b-a3b` | Kapitsa, Metal | 262,144 | 4 | 4,367,951 | 1x 7/8, 2x 11/12, 4x 8/12 |
| `muse-glimmer-1.5-30b` | `meta-models/Muse-Glimmer-1.5-30B-GGUF:INT4-Q4_K` | Splash | 1,048,576 | 4 | 6,795,168 | 1x 12/12, 2x 12/12, 4x 8/8 |
| `nemotron-3.5-lightning-30b-mlx` | `nemotron-3.5-lightning:30b-a3b-mlx` | MLX | 262,144 | 1 | 262,144 allocated | 9/12 |
| `qwen3.8-27b` | `mlx-community/Qwen3.8-27B-4bit` | Splash | 262,144 | 4 | 1,425,408 | 1x 8/8, 2x 12/12, 4x 12/12 |
| `bonsai2.5-27b-pq2` | `prism-ml/Ternary-Bonsai-2.5-27B-GGUF:PQ2_0` | Splash | 262,144 | 4 | 1,683,456 | 1x 8/8, 2x 12/12 |
| `nemotron-3.5-super-mlx` | `nemotron-3.5-super:120b-a12b-nvfp4` | MLX | 524,288 | 1 | 524,288 allocated | 8/8 |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | `nemotron-3.5-bolt:74b-a9b-q3kxl` | llama.cpp | 262,144 | 1 | 262,144 allocated | 8/8 |

</details>

<details>
<summary>Rates at one stream</summary>

| Profile | Out tok/session | Prefill tok/s | Report decode tok/s | pp512 / tg128 |
| -- | --: | --: | --: | -- |
| `qwen3.6-35b-a3b` | 13,474 | 3,647.7 | 249.5 | 6,785 / 480.8 |
| `swift-qwen4-35b-a3b` | 16,820 | 5,607.9 | 241.5 | 5,745 / 294.6 |
| `swift-inkling-2-mini` | 8,800 | 2,982.1 | 159.4 | 4,065 / 159.2 |
| `qwen4-35b-a3b` | 21,640 | 5,458.7 | 236.3 | 5,692 / 268.9 |
| `inkling-2-mini` | 17,712 | 2,855.9 | 161.7 | 4,164 / 155.1 |
| `qwen3.8-flash-next-iq3s` | 24,422 | 2,495.4 | 144.3 | 2,841 / 279.5 |
| `flint-gguf` | 26,684 | 2,815.3 | 230.7 | 5,254 / 285.5 |
| `ornith1.5-35b-a3b` | 28,056 | 3,929.4 | 258.6 | 6,565 / 348.5 |
| `clover-35b-a3b` | 12,609 | 2,878.4 | 144.6 | -- |
| `muse-glimmer-1.5-30b` | 14,170 | 899.0 | 106.7 | 1,263 / 123.5 |
| `nemotron-3.5-lightning-30b-mlx` | 18,920 | 2,949.4 | 149.4 | 3,343 / 175.3 |
| `qwen3.8-27b` | 36,110 | 979.8 | 97.0 | 1,463 / 149.5 |
| `bonsai2.5-27b-pq2` | 36,535 | 753.6 | 139.4 | 1,066 / 216.7 |
| `nemotron-3.5-super-mlx` | 18,848 | 991.9 | 61.2 | -- |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | 16,850 | 908.8 | 38.1 | -- |

</details>

<details>
<summary>Session JSON per row</summary>

| Profile | Session JSON |
| -- | -- |
| `qwen3.6-35b-a3b` | `20261210T115204.441625+0000_splash_qwen3-6-35b-a3b_session.json` |
| `swift-qwen4-35b-a3b` | `20261223T025559.484858+0000_splash_swift-qwen4-35b-a3b_session.json` |
| `swift-inkling-2-mini` | `20261223T044333.923613+0000_splash_swift-inkling-2-mini_session.json` |
| `qwen4-35b-a3b` | `20261222T205955.619335+0000_splash_qwen4-35b-a3b_session.json` |
| `inkling-2-mini` | `20261223T053931.409022+0000_splash_inkling-2-mini_session.json` |
| `qwen3.8-flash-next-iq3s` | `20261222T223246.511879+0000_splash_qwen3-8-flash-next-iq3s_session.json` |
| `flint-gguf` | `20261210T125653.377566+0000_splash_flint-gguf_session.json` |
| `ornith1.5-35b-a3b` | `20261210T065959.812624+0000_splash_ornith1-5-35b-a3b_session.json` |
| `clover-35b-a3b` | `20261225T112217.378227+0000_kapitsa_clover-35b-a3b_session.json` |
| `muse-glimmer-1.5-30b` | `20261222T135021.273448+0000_splash_muse-glimmer-1-5-30b_session.json` |
| `nemotron-3.5-lightning-30b-mlx` | `20261211T054219.416865+0000_ollama_nemotron-3-5-lightning-30b-mlx_session.json` |
| `qwen3.8-27b` | `20261210T151155.839283+0000_splash_qwen3-8-27b_session.json` |
| `bonsai2.5-27b-pq2` | `20261211T022553.822915+0000_splash_bonsai2-5-27b-pq2_session.json` |
| `nemotron-3.5-super-mlx` | `20261211T075111.669164+0000_ollama_nemotron-3-5-super-mlx_session.json` |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | `20261211T104551.080273+0000_ollama_nemotron-3-5-bolt-74b-a9b-q3kxl_session.json` |

</details>

- `swift-qwen4-35b-a3b`: Measured at 929,792 context; serves 1,048,576 (operator).
- `qwen4-35b-a3b`: Measured at 929,792 context; serves 1,048,576 (operator).
- `muse-glimmer-1.5-30b`: The 4x proof needs 14,400 s request timeouts.

<!-- /results:audit -->

- Ollama's MLX profiles run on the MLX runner, which serializes requests
  to one slot. `nemotron-3.5-super-mlx` (Super VL 120B-A12B, NVFP4) leaves
  about 14 GiB available at 524,288.
- `ornith1.5-35b-a3b` decodes with the Qwen3.6-35B-A3B DFlash2 draft, a
  structural twin; `qwen4-35b-a3b` and `inkling-2-mini` with their own.
  Qwen4's template thinks adaptively: most tool steps stream no reasoning.
- `clover-35b-a3b` decodes self-speculatively on Kapitsa.

All sessions ran on llm-audit-bench 4.0.0 and macOS 27.2.1.

## Interactive profiles

Served for interactive agentic sessions, never ranked for audits. ds4's
decode measurements are in [ds4/BENCHMARKS.md](../../ds4/BENCHMARKS.md).

<!-- results:interactive -->

| Profile | Runtime | Tier | Sessions/h | Range | 1x | Vuln score [95% CI] | Measured |
| -- | -- | -- | --: | -- | --: | -- | -- |
| `deepseek-v4-flash-q2` | ds4 3ac9b79 | MoE | 7.88 @1x | 7.74-8.02 | 7.88 | +0.71 [+0.35, +0.90] | 2026-12-19 |
| `deepseek-v4.1-flash-1214-q2` | ds4 3ac9b79 | MoE | 2.58 @1x | 2.52-2.65 | 2.58 | +0.86 [+0.52, +0.98] | 2026-12-20 |
| `glm5.3-flash-q2` | ds4 3ac9b79 | MoE | 5.79 @1x | 5.49-6.20 | 5.79 | +0.86 [+0.52, +0.98] | 2026-12-22 |
| `mistral-5-nano-mxfp4` | ds4 3ac9b79 | MoE | 5.78 @1x | 2.62-8.94 | 5.78 | +0.86 [+0.52, +0.98] | 2026-12-19 |
| `hy4-flash` | Kapitsa 0.2.45 | MoE | 4.81 @1x | 4.36-5.27 | 4.81 | +0.86 [+0.52, +0.98] | 2026-12-25 |
| `ornith1.5-122b` | Splash 1.8.0 | MoE | 24.29 @4x | 21.85-25.36 | 17.19 | not scored | 2026-12-13 |

<details>
<summary>Model, operating point and completed sessions</summary>

| Profile | Model | Engine | Context | Slots | KV pool | Complete |
| -- | -- | -- | --: | --: | --: | -- |
| `deepseek-v4-flash-q2` | `deepseek-v4-flash` | ds4, Metal | 524,288 | 1 | 524,288 | 8/8 |
| `deepseek-v4.1-flash-1214-q2` | `deepseek-v4.1-flash` | ds4, Metal | 262,144 | 1 | 262,144 | 8/8 |
| `glm5.3-flash-q2` | `glm-5.3-flash` | ds4, Metal | 524,288 | 1 | 524,288 | 12/12 |
| `mistral-5-nano-mxfp4` | `mistral-5-nano` | ds4, Metal | 1,048,576 | 1 | 1,048,576 | 7/8 |
| `hy4-flash` | `hy4-flash` | Kapitsa, Metal | 786,432 | 1 | 821,581 | 8/8 |
| `ornith1.5-122b` | `ornith-ai/Ornith-1.5-122B-MLX-4bit` | Splash | 262,144 | 4 | 2,080,768 | 1x 11/12, 2x 8/8, 4x 12/12 |

</details>

<details>
<summary>Rates at one stream</summary>

| Profile | Out tok/session | Prefill tok/s | Report decode tok/s | pp512 / tg128 |
| -- | --: | --: | --: | -- |
| `deepseek-v4-flash-q2` | 11,960 | 460.9 | 37.1 | 503 / 44.9 |
| `deepseek-v4.1-flash-1214-q2` | 24,065 | 394.3 | 21.6 | 114 / 22.9 |
| `glm5.3-flash-q2` | 13,219 | 271.6 | 31.9 | 351 / 35.1 |
| `mistral-5-nano-mxfp4` | 21,055 | 988.4 | 68.0 | 916 / 66.0 |
| `hy4-flash` | 20,478 | 656.8 | 34.1 | -- |
| `ornith1.5-122b` | 16,026 | 1,461.8 | 99.2 | 2,023 / 176.2 |

</details>

<details>
<summary>Session JSON per row</summary>

| Profile | Session JSON |
| -- | -- |
| `deepseek-v4-flash-q2` | `20261219T230934.774066+0000_ds4_deepseek-v4-flash-q2_session.json` |
| `deepseek-v4.1-flash-1214-q2` | `20261220T053830.991464+0000_ds4_deepseek-v4-1-flash-1214-q2_session.json` |
| `glm5.3-flash-q2` | `20261222T064035.395959+0000_ds4_glm5-3-flash-q2_session.json` |
| `mistral-5-nano-mxfp4` | `20261219T173442.387263+0000_ds4_mistral-5-nano-mxfp4_session.json` |
| `hy4-flash` | `20261225T152441.055169+0000_kapitsa_hy4-flash_session.json` |
| `ornith1.5-122b` | `20261213T143435.274889+0000_splash_ornith1-5-122b_session.json` |

</details>

- `ornith1.5-122b`: Fails the Capability Check (clean rate), so no score.

<!-- /results:interactive -->

## Capability Check

[Capability Check v3](https://github.com/tuminoid/llm-audit-bench) on the
runtimes and dates above; the runbook is
[CAPABILITIES.md](../../CAPABILITIES.md). Exceptions lists every result
other than a plain pass; an audit row's score is in the ranking. Every
row's live model identity matched its config's pin.

<!-- results:capability -->

| Runtime | Profile | Compatibility | Clean samples | Exceptions | Audit aptitude |
| -- | -- | -- | -- | -- | -- |
| Kapitsa 0.2.45 | `clover-35b-a3b` | passed | 34 of 36; fitness 8 of 8 | schema unsupported (refused) | sound 8 of 8 |
| Ollama | `nemotron-3.5-bolt-74b-a9b-q3kxl` | passed | 33 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Ollama | `nemotron-3.5-lightning-30b-mlx` | passed | 34 of 36; fitness 8 of 8 | none | sound 6 of 8 |
| Ollama | `nemotron-3.5-super-mlx` | passed | 35 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash 1.8.0 | `bonsai2.5-27b-pq2` | passed | 33 of 36; fitness 8 of 8 | none | sound 7 of 8 |
| Splash 1.8.0 | `flint-gguf` | passed | 35 of 36; fitness 7 of 8 | thinking off untested | sound 7 of 7 |
| Splash 1.9.1 | `inkling-2-mini` | passed | 36 of 36; fitness 8 of 8 | thinking off untested | sound 8 of 8 |
| Splash 1.9.1 | `muse-glimmer-1.5-30b` | passed | 36 of 36; fitness 8 of 8 | thinking off untested | sound 7 of 8 |
| Splash 1.8.0 | `ornith1.5-35b-a3b` | passed | 34 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash 1.8.0 | `qwen3.6-35b-a3b` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash 1.8.0 | `qwen3.8-27b` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash 1.9.1 | `qwen3.8-flash-next-iq3s` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash 1.9.1 | `qwen4-35b-a3b` | passed | 36 of 36; fitness 8 of 8 | unaided document ignored | sound 8 of 8 |
| Splash 1.9.1 | `swift-inkling-2-mini` | passed | 36 of 36; fitness 8 of 8 | thinking off untested | sound 7 of 8 |
| Splash 1.9.1 | `swift-qwen4-35b-a3b` | passed | 35 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| ds4 | `deepseek-v4-flash-q2` | passed | 33 of 36; fitness 7 of 8 | schema ignored (broken) | +0.71 [+0.35, +0.90]; sound 6 of 7 |
| ds4 | `deepseek-v4.1-flash-1214-q2` | passed | 35 of 36; fitness 8 of 8 | schema ignored (broken) | +0.86 [+0.52, +0.98]; sound 8 of 8 |
| ds4 | `glm5.3-flash-q2` | passed | 36 of 36; fitness 8 of 8 | schema ignored (broken) | +0.86 [+0.52, +0.98]; sound 8 of 8 |
| ds4 | `mistral-5-nano-mxfp4` | passed | 36 of 36; fitness 8 of 8 | schema ignored (broken) | +0.86 [+0.52, +0.98]; sound 8 of 8 |
| Kapitsa 0.2.45 | `hy4-flash` | passed | 36 of 36; fitness 8 of 8 | none | +0.86 [+0.52, +0.98]; sound 8 of 8 |
| Splash 1.8.0 | `ornith1.5-122b` | failed (clean_rate) | 17 of 22; fitness 8 of 8 | none | not scored |

<details>
<summary>Campaign, identity and capability JSON per row</summary>

| Profile | Campaign | Model identity | Measured | Capability JSON |
| -- | -- | -- | -- | -- |
| `clover-35b-a3b` | yes | `4b0402b65e52` | 2026-12-25 | `20261225T112131.095138+0000_kapitsa_clover-35b-a3b.json` |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | yes | `bdeed349c1c2` | 2026-12-02 | `20261202T171047.962888+0000_ollama_nemotron-3-5-bolt-74b-a9b-q3kxl.json` |
| `nemotron-3.5-lightning-30b-mlx` | yes | `d1e17d7dabac` | 2026-12-02 | `20261202T112059.916295+0000_ollama_nemotron-3-5-lightning-30b-mlx.json` |
| `nemotron-3.5-super-mlx` | yes | `aba4cee1e75e` | 2026-12-03 | `20261203T134952.273592+0000_ollama_nemotron-3-5-super-mlx.json` |
| `bonsai2.5-27b-pq2` | yes | `28a7093cc25b` | 2026-12-10 | `20261210T201242.588592+0000_splash_bonsai2-5-27b-pq2.json` |
| `flint-gguf` | yes | `20468edfc38a` | 2026-12-10 | `20261210T125630.532142+0000_splash_flint-gguf.json` |
| `inkling-2-mini` | yes | `8078d149286e` | 2026-12-23 | `20261223T053844.094175+0000_splash_inkling-2-mini.json` |
| `muse-glimmer-1.5-30b` | yes | `916bf4e6737f` | 2026-12-22 | `20261222T112440.759238+0000_splash_muse-glimmer-1-5-30b.json` |
| `ornith1.5-35b-a3b` | yes | `19504d912fa8` | 2026-12-10 | `20261210T065939.720859+0000_splash_ornith1-5-35b-a3b.json` |
| `qwen3.6-35b-a3b` | yes | `38740b847e4c` | 2026-12-10 | `20261210T115140.481683+0000_splash_qwen3-6-35b-a3b.json` |
| `qwen3.8-27b` | yes | `10c35caafbb8` | 2026-12-10 | `20261210T151124.128232+0000_splash_qwen3-8-27b.json` |
| `qwen3.8-flash-next-iq3s` | yes | `ed59f92082b1` | 2026-12-22 | `20261222T223110.327328+0000_splash_qwen3-8-flash-next-iq3s.json` |
| `qwen4-35b-a3b` | yes | `85a51187d937` | 2026-12-22 | `20261222T205855.799943+0000_splash_qwen4-35b-a3b.json` |
| `swift-inkling-2-mini` | yes | `9200a6d7c23b` | 2026-12-23 | `20261223T034951.546912+0000_splash_swift-inkling-2-mini.json` |
| `swift-qwen4-35b-a3b` | yes | `660ec6cb76af` | 2026-12-23 | `20261223T025500.467180+0000_splash_swift-qwen4-35b-a3b.json` |
| `deepseek-v4-flash-q2` | no | `f71f23d552d6` | 2026-12-19 | `20261219T230857.958594+0000_ds4_deepseek-v4-flash-q2.json` |
| `deepseek-v4.1-flash-1214-q2` | no | `e16f882c5014` | 2026-12-20 | `20261220T053753.102276+0000_ds4_deepseek-v4-1-flash-1214-q2.json` |
| `glm5.3-flash-q2` | yes | `b2fa29d7a6b4` | 2026-12-22 | `20261222T055300.266397+0000_ds4_glm5-3-flash-q2.json` |
| `mistral-5-nano-mxfp4` | yes | `f945e289c70e` | 2026-12-19 | `20261219T164009.819469+0000_ds4_mistral-5-nano-mxfp4.json` |
| `hy4-flash` | yes | `5f41b03efbd7` | 2026-12-25 | `20261225T152213.175817+0000_kapitsa_hy4-flash.json` |
| `ornith1.5-122b` | yes | `06a57aba4fba` | 2026-12-13 | `20261213T143258.093058+0000_splash_ornith1-5-122b.json` |

</details>

<!-- /results:capability -->

- Splash `ornith1.5-122b` fails on clean rate: five vulnerability answers
  wrap a correct verdict in prose, past the floor, which stops the check
  after 14 of 28 cases. Its 35B sibling passes. It is interactive by
  operator decision, so its session above is not ranked; its config holds
  the diagnosis and the retest condition.
- ds4 `glm5.3-flash-q2` runs with the repository's GLM tool-argument patch;
  unpatched ds4 returns every argument as a JSON string (see
  [ds4/BENCHMARKS.md](../../ds4/BENCHMARKS.md#capability-check-v3)).
  Its config also limits the reasoning, because the model otherwise loops
  until the output limit and fails most checks (see
  [the measurements](../../ds4/BENCHMARKS.md#glm-53-flash-with-a-reasoning-limit-2026-12-22)).
- Kapitsa `hy4-flash` runs with two pack fixes in its serving view; without
  them Kapitsa garbles numbers and the model loses its tool calls (see
  [its config](../../kapitsa/models/hy4-flash.conf)).
- Schema enforcement never gates; ds4 has no `response_format`.
