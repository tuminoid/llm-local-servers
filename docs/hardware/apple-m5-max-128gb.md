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

- **Many agents in parallel:** `swift-qwen4-35b-a3b` (Splash), 83.12 sessions/h
  at 4 streams; within its measured range: `qwen3.6-35b-a3b` (Splash).
- **One agent at a time, fastest:** `qwen3.6-35b-a3b` (Splash), 57.31
  sessions/h at one stream.
- **One agent at a time, best audit score:** `muse-glimmer-1.5-30b` (Splash),
  +0.93 [+0.78, +0.98] with 40/40 (100%) vulnerabilities found and 3/40 (8%)
  false alarms, 22.05 sessions/h at one stream; same score:
  `qwen3.8-flash-next-iq3s` (Splash).

<!-- /results:picks -->

## Audit ranking

The [AuditBench v4](https://github.com/tuminoid/llm-audit-bench) `session`
profile at each conf's declared sampling: a 52k opening, ten 2k evidence
files read through tool calls, then a report the model writes at depth,
every call capped at a quarter of the context. Each batch drains a queue
of at least four sessions. The harness climbs 1, 2, 4 and 8 streams while
at least 3/4 of a rung's sessions complete and it gains 10%.

- A row ranks when it passes Capability Check v4 and publishes a stream
  count at which at least 3/4 of the sessions completed. Sessions/h counts
  completed sessions only. `=n` marks a row whose measured
  range reaches the row above it.
- Sessions/h is the median at that stream count, Range the lowest and
  highest of its two or three samples, 1x the median at one stream.
- The vuln score is the Capability Check's audit aptitude: true-positive
  minus false-positive rate on 80 OWASP BenchmarkPython cases, half of them
  vulnerable (+1 perfect, 0 chance), with its 95% interval of about +-0.15.
  An unjudged case counts against it. It never ranks.
- A row's model, quantization and runtime are measured together: rows
  compare deployments, not runtimes, and a MoE or hybrid row is not
  comparable with a dense one.

<!-- results:audit -->

| # | Profile | Runtime | Tier | Sessions/h | Range | 1x | Vulns found | False alarms | Vuln score [95% CI] | Measured |
| --: | -- | -- | -- | --: | -- | --: | -- | -- | -- | -- |
| 1 | `swift-qwen4-35b-a3b` | Splash 1.9.2 | MoE | 83.12 @4x | 82.87-83.52 | 51.24 | 40/40 (100%) | 14/40 (35%), 1 unjudged | +0.62 [+0.44, +0.75] | 2026-12-26 |
| =1 | `qwen3.6-35b-a3b` | Splash 1.9.2 | MoE | 81.01 @2x | 77.15-84.86 | 57.31 | 40/40 (100%) | 27/40 (68%) | +0.32 [+0.16, +0.46] | 2026-12-26 |
| 3 | `qwen4-35b-a3b` | Splash 1.9.2 | MoE | 64.89 @4x | 53.61-66.17 | 43.53 | 40/40 (100%) | 16/40 (40%), 3 unjudged | +0.52 [+0.34, +0.66] | 2026-12-26 |
| =3 | `swift-inkling-2-mini` | Splash 1.9.2 | MoE | 64.10 @4x | 61.71-66.49 | 39.96 | 39/40 (98%) | 2/40 (5%) | +0.92 [+0.78, +0.98] | 2026-12-27 |
| 5 | `ornith1.5-35b-a3b` | Splash 1.9.2 | MoE | 44.02 @4x | 41.70-46.34 | 28.67 | 40/40 (100%) | 12/40 (30%), 1 unjudged | +0.68 [+0.49, +0.79] | 2026-12-26 |
| 6 | `inkling-2-mini` | Splash 1.9.2 | MoE | 35.57 @4x | 28.23-38.96 | 25.92 | 40/40 (100%) | 7/40 (18%) | +0.82 [+0.66, +0.91] | 2026-12-26 |
| =6 | `qwen3.8-flash-next-iq3s` | Splash 1.9.2 | MoE | 33.51 @4x | 32.87-34.16 | 20.36 | 40/40 (100%) | 3/40 (8%) | +0.93 [+0.78, +0.98] | 2026-12-26 |
| =6 | `muse-glimmer-1.5-30b` | Splash 1.9.2 | dense | 29.80 @4x | 26.96-33.97 | 22.05 | 40/40 (100%) | 3/40 (8%) | +0.93 [+0.78, +0.98] | 2026-12-26 |
| =6 | `clover-35b-a3b` | Kapitsa 0.2.45 | MoE | 29.10 @2x | 14.68-37.32 | 23.05 | 40/40 (100%) | 12/40 (30%), 1 unjudged | +0.68 [+0.49, +0.79] | 2026-12-25 |
| 10 | `nemotron-3.5-super-mlx` | Ollama 0.40.19 | hybrid MoE | 9.67 @1x | 9.06-10.29 | 9.67 | 40/40 (100%) | 15/40 (38%) | +0.62 [+0.44, +0.75] | 2026-12-11 |
| 11 | `nemotron-3.5-bolt-74b-a9b-q3kxl` | Ollama 0.40.19 | hybrid MoE | 6.95 @1x | 5.89-8.00 | 6.95 | 39/40 (98%), 1 unjudged | 16/40 (40%), 4 unjudged | +0.48 [+0.29, +0.62] | 2026-12-11 |

Not ranked:

| Profile | Runtime | Sessions/h | Why |
| -- | -- | --: | -- |
| `nemotron-3.5-lightning-30b-mlx` | Ollama 0.40.19 | 23.69 @1x | Capability Check failed (clean_rate) |

<details>
<summary>Model, operating point and completed sessions</summary>

| Profile | Model | Engine | Context | Slots | KV pool | Complete |
| -- | -- | -- | --: | --: | --: | -- |
| `swift-qwen4-35b-a3b` | `ukisai/Swift-Qwen4-35B-A3B-GGUF:Q4_K_M` | Splash | 929,792 | 4 | 3,784,704 | 1x 8/8, 2x 12/12, 4x 12/12 |
| `qwen3.6-35b-a3b` | `mlx-community/Qwen3.6-35B-A3B-4bit` | Splash | 262,144 | 4 | 4,399,104 | 1x 8/8, 2x 8/8, 4x 10/12 |
| `qwen4-35b-a3b` | `unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_M` | Splash | 929,792 | 4 | 3,784,704 | 1x 8/8, 2x 8/8, 4x 11/12 |
| `swift-inkling-2-mini` | `ukisai/Swift-Inkling-2-Mini-GGUF:Q4_K_M` | Splash | 262,144 | 4 | 2,790,240 | 1x 7/8, 2x 10/12, 4x 8/8 |
| `ornith1.5-35b-a3b` | `ornith-ai/Ornith-1.5-35B-A3B-MLX-4bit` | Splash | 262,144 | 4 | 4,489,216 | 1x 12/12, 2x 11/12, 4x 8/8 |
| `inkling-2-mini` | `unsloth/Inkling-2-Mini-GGUF:UD-Q4_K_M` | Splash | 262,144 | 4 | 2,872,160 | 1x 10/12, 2x 10/12, 4x 10/12 |
| `qwen3.8-flash-next-iq3s` | `ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF:IQ3_S` | Splash | 262,144 | 4 | 3,334,144 | 1x 8/8, 2x 12/12, 4x 8/8 |
| `muse-glimmer-1.5-30b` | `meta-models/Muse-Glimmer-1.5-30B-GGUF:INT4-Q4_K` | Splash | 1,048,576 | 4 | 6,967,200 | 1x 12/12, 2x 8/8, 4x 11/12 |
| `clover-35b-a3b` | `clover-35b-a3b` | Kapitsa, Metal | 262,144 | 4 | 4,367,951 | 1x 7/8, 2x 11/12, 4x 8/12 |
| `nemotron-3.5-super-mlx` | `nemotron-3.5-super:120b-a12b-nvfp4` | MLX | 524,288 | 1 | 524,288 allocated | 8/8 |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | `nemotron-3.5-bolt:74b-a9b-q3kxl` | llama.cpp | 262,144 | 1 | 262,144 allocated | 8/8 |
| `nemotron-3.5-lightning-30b-mlx` | `nemotron-3.5-lightning:30b-a3b-mlx` | MLX | 262,144 | 1 | 262,144 allocated | 9/12 |

</details>

<details>
<summary>Rates at one stream</summary>

| Profile | Out tok/session | Prefill tok/s | Report decode tok/s | pp512 / tg128 |
| -- | --: | --: | --: | -- |
| `swift-qwen4-35b-a3b` | 14,348 | 7,303.4 | 242.1 | 6,713 / 330.6 |
| `qwen3.6-35b-a3b` | 14,355 | 5,431.2 | 306.1 | 8,703 / 582.1 |
| `qwen4-35b-a3b` | 17,084 | 7,275.9 | 246.6 | 6,717 / 312.7 |
| `swift-inkling-2-mini` | 9,609 | 3,107.8 | 163.1 | 4,180 / 153.9 |
| `ornith1.5-35b-a3b` | 27,018 | 5,418.3 | 274.1 | 8,405 / 366.9 |
| `inkling-2-mini` | 15,977 | 2,765.0 | 157.9 | 4,107 / 151.9 |
| `qwen3.8-flash-next-iq3s` | 20,704 | 2,810.0 | 140.9 | 3,083 / 304.5 |
| `muse-glimmer-1.5-30b` | 14,078 | 1,242.3 | 129.2 | 2,289 / 139.4 |
| `clover-35b-a3b` | 12,609 | 2,878.4 | 144.6 | -- |
| `nemotron-3.5-super-mlx` | 18,848 | 991.9 | 61.2 | -- |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | 16,850 | 908.8 | 38.1 | -- |
| `nemotron-3.5-lightning-30b-mlx` | 18,920 | 2,949.4 | 149.4 | 3,343 / 175.3 |

</details>

<details>
<summary>Session JSON per row</summary>

| Profile | Session JSON |
| -- | -- |
| `swift-qwen4-35b-a3b` | `20261226T122236.146597+0000_splash_swift-qwen4-35b-a3b_session.json` |
| `qwen3.6-35b-a3b` | `20261226T101807.051811+0000_splash_qwen3-6-35b-a3b_session.json` |
| `qwen4-35b-a3b` | `20261226T113548.348699+0000_splash_qwen4-35b-a3b_session.json` |
| `swift-inkling-2-mini` | `20261227T010144.641642+0000_splash_swift-inkling-2-mini_session.json` |
| `ornith1.5-35b-a3b` | `20261226T152621.044606+0000_splash_ornith1-5-35b-a3b_session.json` |
| `inkling-2-mini` | `20261226T135901.478197+0000_splash_inkling-2-mini_session.json` |
| `qwen3.8-flash-next-iq3s` | `20261226T170212.557667+0000_splash_qwen3-8-flash-next-iq3s_session.json` |
| `muse-glimmer-1.5-30b` | `20261226T201712.030323+0000_splash_muse-glimmer-1-5-30b_session.json` |
| `clover-35b-a3b` | `20261225T112217.378227+0000_kapitsa_clover-35b-a3b_session.json` |
| `nemotron-3.5-super-mlx` | `20261211T075111.669164+0000_ollama_nemotron-3-5-super-mlx_session.json` |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | `20261211T104551.080273+0000_ollama_nemotron-3-5-bolt-74b-a9b-q3kxl_session.json` |
| `nemotron-3.5-lightning-30b-mlx` | `20261211T054219.416865+0000_ollama_nemotron-3-5-lightning-30b-mlx_session.json` |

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

| Profile | Runtime | Tier | Sessions/h | Range | 1x | Vulns found | False alarms | Vuln score [95% CI] | Measured |
| -- | -- | -- | --: | -- | --: | -- | -- | -- | -- |
| `deepseek-v4-flash-q2` | ds4 3ac9b79 | MoE | 7.88 @1x | 7.74-8.02 | 7.88 | 40/40 (100%) | 4/40 (10%), 4 unjudged | +0.80 [+0.63, +0.89] | 2026-12-19 |
| `deepseek-v4.1-flash-1214-q2` | ds4 3ac9b79 | MoE | 2.58 @1x | 2.52-2.65 | 2.58 | 39/40 (98%), 1 unjudged | 0/40 (0%) | +0.98 [+0.85, +1.00] | 2026-12-20 |
| `glm5.3-flash-q2` | ds4 3ac9b79 | MoE | 5.79 @1x | 5.49-6.20 | 5.79 | 40/40 (100%) | 8/40 (20%), 4 unjudged | +0.70 [+0.52, +0.81] | 2026-12-22 |
| `mistral-5-nano-mxfp4` | ds4 3ac9b79 | MoE | 5.78 @1x | 2.62-8.94 | 5.78 | 40/40 (100%) | 0/40 (0%) | +1.00 [+0.89, +1.00] | 2026-12-19 |
| `hy4-flash` | Kapitsa 0.2.45 | MoE | 4.81 @1x | 4.36-5.27 | 4.81 | 40/40 (100%) | 2/40 (5%) | +0.95 [+0.81, +1.00] | 2026-12-25 |
| `ornith1.5-122b` | Splash 1.9.2 | MoE | 25.71 @4x | 21.12-30.31 | 15.43 | -- | -- | not scored | 2026-12-26 |

<details>
<summary>Model, operating point and completed sessions</summary>

| Profile | Model | Engine | Context | Slots | KV pool | Complete |
| -- | -- | -- | --: | --: | --: | -- |
| `deepseek-v4-flash-q2` | `deepseek-v4-flash` | ds4, Metal | 524,288 | 1 | 524,288 | 8/8 |
| `deepseek-v4.1-flash-1214-q2` | `deepseek-v4.1-flash` | ds4, Metal | 262,144 | 1 | 262,144 | 8/8 |
| `glm5.3-flash-q2` | `glm-5.3-flash` | ds4, Metal | 524,288 | 1 | 524,288 | 12/12 |
| `mistral-5-nano-mxfp4` | `mistral-5-nano` | ds4, Metal | 1,048,576 | 1 | 1,048,576 | 7/8 |
| `hy4-flash` | `hy4-flash` | Kapitsa, Metal | 786,432 | 1 | 821,581 | 8/8 |
| `ornith1.5-122b` | `ornith-ai/Ornith-1.5-122B-MLX-4bit` | Splash | 262,144 | 4 | 2,105,344 | 1x 7/8, 2x 8/8, 4x 7/8 |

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
| `ornith1.5-122b` | 17,430 | 1,881.3 | 110.8 | 2,825 / 214.1 |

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
| `ornith1.5-122b` | `20261226T183306.704427+0000_splash_ornith1-5-122b_session.json` |

</details>

- `ornith1.5-122b`: Fails the Capability Check (clean rate), so no score.

<!-- /results:interactive -->

## Capability Check

[Capability Check v4](https://github.com/tuminoid/llm-audit-bench) on the
runtimes and dates above; the runbook is
[CAPABILITIES.md](../../CAPABILITIES.md). Exceptions lists every result
other than a plain pass; an audit row's score is in the ranking. Every
row's live model identity matched its config's pin.

<!-- results:capability -->

| Runtime | Profile | Compatibility | Clean samples | Exceptions | Audit aptitude |
| -- | -- | -- | -- | -- | -- |
| Kapitsa 0.2.45 | `clover-35b-a3b` | passed | 87 of 88; fitness 8 of 8 | schema unsupported (refused) | sound 8 of 8 |
| Ollama 0.40.19 | `nemotron-3.5-bolt-74b-a9b-q3kxl` | passed | 82 of 88; fitness 7 of 8 | none | sound 7 of 7 |
| Ollama 0.40.19 | `nemotron-3.5-super-mlx` | passed | 88 of 88; fitness 8 of 8 | none | sound 8 of 8 |
| Splash 1.9.2 | `inkling-2-mini` | passed | 88 of 88; fitness 8 of 8 | thinking off untested | sound 7 of 8 |
| Splash 1.9.2 | `muse-glimmer-1.5-30b` | passed | 88 of 88; fitness 8 of 8 | thinking off untested | sound 8 of 8 |
| Splash 1.9.2 | `ornith1.5-35b-a3b` | passed | 87 of 88; fitness 8 of 8 | unaided document json_only | sound 7 of 8 |
| Splash 1.9.2 | `qwen3.6-35b-a3b` | passed | 87 of 88; fitness 7 of 8 | none | sound 6 of 7 |
| Splash 1.9.2 | `qwen3.8-flash-next-iq3s` | passed | 88 of 88; fitness 8 of 8 | none | sound 7 of 8 |
| Splash 1.9.2 | `qwen4-35b-a3b` | passed | 85 of 88; fitness 8 of 8 | none | sound 8 of 8 |
| Splash 1.9.2 | `swift-inkling-2-mini` | passed | 88 of 88; fitness 8 of 8 | thinking off untested | sound 8 of 8 |
| Splash 1.9.2 | `swift-qwen4-35b-a3b` | passed | 87 of 88; fitness 8 of 8 | none | sound 8 of 8 |
| Ollama 0.40.19 | `nemotron-3.5-lightning-30b-mlx` | failed (clean_rate) | 50 of 59; fitness 8 of 8 | none | not scored |
| ds4 3ac9b79 | `deepseek-v4-flash-q2` | passed | 83 of 88; fitness 7 of 8 | schema ignored (broken) | +0.80 [+0.63, +0.89]; sound 6 of 7 |
| ds4 3ac9b79 | `deepseek-v4.1-flash-1214-q2` | passed | 87 of 88; fitness 8 of 8 | schema ignored (broken) | +0.98 [+0.85, +1.00]; sound 8 of 8 |
| ds4 3ac9b79 | `glm5.3-flash-q2` | passed | 84 of 88; fitness 8 of 8 | schema ignored (broken) | +0.70 [+0.52, +0.81]; sound 8 of 8 |
| ds4 3ac9b79 | `mistral-5-nano-mxfp4` | passed | 88 of 88; fitness 8 of 8 | schema ignored (broken) | +1.00 [+0.89, +1.00]; sound 8 of 8 |
| Kapitsa 0.2.45 | `hy4-flash` | passed | 88 of 88; fitness 8 of 8 | none | +0.95 [+0.81, +1.00]; sound 8 of 8 |
| Splash 1.9.2 | `ornith1.5-122b` | failed (clean_rate) | 57 of 67; fitness 8 of 8 | none | not scored |

<details>
<summary>Campaign, identity and capability JSON per row</summary>

| Profile | Campaign | Model identity | Measured | Capability JSON |
| -- | -- | -- | -- | -- |
| `clover-35b-a3b` | yes | `4b0402b65e52` | 2026-12-27 | `20261227T141541.191714+0000_kapitsa_clover-35b-a3b.json` |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | yes | `bdeed349c1c2` | 2026-12-28 | `20261228T092228.450312+0000_ollama_nemotron-3-5-bolt-74b-a9b-q3kxl.json` |
| `nemotron-3.5-super-mlx` | yes | `aba4cee1e75e` | 2026-12-28 | `20261228T015040.779363+0000_ollama_nemotron-3-5-super-mlx.json` |
| `inkling-2-mini` | yes | `8078d149286e` | 2026-12-27 | `20261227T123034.834157+0000_splash_inkling-2-mini.json` |
| `muse-glimmer-1.5-30b` | yes | `916bf4e6737f` | 2026-12-27 | `20261227T111726.716899+0000_splash_muse-glimmer-1-5-30b.json` |
| `ornith1.5-35b-a3b` | yes | `19504d912fa8` | 2026-12-27 | `20261227T125052.978237+0000_splash_ornith1-5-35b-a3b.json` |
| `qwen3.6-35b-a3b` | yes | `38740b847e4c` | 2026-12-27 | `20261227T112711.444633+0000_splash_qwen3-6-35b-a3b.json` |
| `qwen3.8-flash-next-iq3s` | yes | `ed59f92082b1` | 2026-12-27 | `20261227T134420.045079+0000_splash_qwen3-8-flash-next-iq3s.json` |
| `qwen4-35b-a3b` | yes | `85a51187d937` | 2026-12-27 | `20261227T104445.070135+0000_splash_qwen4-35b-a3b.json` |
| `swift-inkling-2-mini` | yes | `9200a6d7c23b` | 2026-12-27 | `20261227T120654.925001+0000_splash_swift-inkling-2-mini.json` |
| `swift-qwen4-35b-a3b` | yes | `660ec6cb76af` | 2026-12-27 | `20261227T115641.879983+0000_splash_swift-qwen4-35b-a3b.json` |
| `nemotron-3.5-lightning-30b-mlx` | yes | `d1e17d7dabac` | 2026-12-27 | `20261227T230900.458600+0000_ollama_nemotron-3-5-lightning-30b-mlx.json` |
| `deepseek-v4-flash-q2` | no | `f71f23d552d6` | 2026-12-28 | `20261228T035721.008064+0000_ds4_deepseek-v4-flash-q2.json` |
| `deepseek-v4.1-flash-1214-q2` | no | `e16f882c5014` | 2026-12-28 | `20261228T145914.621177+0000_ds4_deepseek-v4-1-flash-1214-q2.json` |
| `glm5.3-flash-q2` | yes | `b2fa29d7a6b4` | 2026-12-27 | `20261227T214318.074934+0000_ds4_glm5-3-flash-q2.json` |
| `mistral-5-nano-mxfp4` | yes | `f945e289c70e` | 2026-12-27 | `20261227T155522.784395+0000_ds4_mistral-5-nano-mxfp4.json` |
| `hy4-flash` | yes | `5f41b03efbd7` | 2026-12-27 | `20261227T183223.828653+0000_kapitsa_hy4-flash.json` |
| `ornith1.5-122b` | yes | `06a57aba4fba` | 2026-12-27 | `20261227T144705.248821+0000_splash_ornith1-5-122b.json` |

</details>

<!-- /results:capability -->

- Splash `ornith1.5-122b` fails on clean rate: ten vulnerability answers
  break the answer format, past the floor, which stops the check after 59 of
  80 cases. Its 35B sibling passes. It is interactive by
  operator decision, so its session above is not ranked; its config holds
  the diagnosis and the retest condition.
- Ollama `nemotron-3.5-lightning-30b-mlx` fails on clean rate: five
  vulnerability answers break the answer format and four leak a raw
  `</think>`, past the floor, which stops the check after 51 of 80 cases.
- ds4 `glm5.3-flash-q2` runs with the repository's GLM tool-argument patch;
  unpatched ds4 returns every argument as a JSON string (see
  [ds4/BENCHMARKS.md](../../ds4/BENCHMARKS.md#capability-check)).
  Its config also limits the reasoning, because the model otherwise loops
  until the output limit and fails most checks (see
  [the measurements](../../ds4/BENCHMARKS.md#glm-53-flash-with-a-reasoning-limit-2026-12-22)).
- Kapitsa `hy4-flash` runs with two pack fixes in its serving view; without
  them Kapitsa garbles numbers and the model loses its tool calls (see
  [its config](../../kapitsa/models/hy4-flash.conf)).
- Schema enforcement never gates; ds4 has no `response_format`.
