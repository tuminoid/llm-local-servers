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
  4 streams.
- **One agent at a time, fastest:** `qwen3.6-35b-a3b` (Splash), 39.24
  sessions/h at one stream; within its measured range: `qwen3.6-35b-a3b-splash`
  (LM Studio).
- **One agent at a time, best audit score:** `qwen3.8-flash-next-iq3s`
  (Splash), +0.86 [+0.52, +0.98], 18.50 sessions/h at one stream.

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
| 1 | `qwen3.6-35b-a3b` | Splash | MoE | 76.33 @4x | 69.44-76.62 | 39.24 | +0.36 [+0.02, +0.60] | 2026-12-10 |
| 2 | `qwen4-35b-a3b` | Splash | MoE | 42.55 @2x | 39.74-45.35 | 30.70 | +0.43 [+0.08, +0.67] | 2026-12-10 |
| 3 | `flint-gguf` | Splash | MoE | 32.43 @2x | 29.23-33.77 | 23.97 | +0.36 [-0.01, +0.64] | 2026-12-10 |
| =3 | `qwen3.6-35b-a3b-splash` | LM Studio | MoE | 31.51 @1x | 23.03-39.99 | 31.51 | +0.43 [+0.08, +0.67] | 2026-12-11 |
| =3 | `ornith1.5-35b-a3b` | Splash | MoE | 29.79 @2x | 28.77-32.35 | 28.99 | +0.64 [+0.28, +0.84] | 2026-12-10 |
| =3 | `clover-35b-a3b` | Kapitsa | MoE | 29.23 @2x | 14.78-38.30 | 22.13 | +0.36 [+0.00, +0.62] | 2026-12-11 |
| =3 | `inkling-2-mini` | Splash | MoE | 28.25 @4x | 27.54-28.96 | 21.29 | +0.71 [+0.36, +0.89] | 2026-12-10 |
| =3 | `nemotron-3.5-lightning-30b-mlx` | Ollama | hybrid MoE | 23.69 @1x | 3.75-29.02 | 23.69 | +0.43 [+0.08, +0.67] | 2026-12-11 |
| =3 | `qwen3.8-flash-next-iq3s` | Splash | MoE | 18.50 @1x | 18.01-18.98 | 18.50 | +0.86 [+0.52, +0.98] | 2026-12-10 |
| 10 | `muse-glimmer-30b-mlx` | Ollama | dense | 14.42 @1x | 13.30-15.54 | 14.42 | +0.71 [+0.36, +0.89] | 2026-12-11 |
| 11 | `qwen3.8-27b` | Splash | dense | 11.49 @4x | 10.98-11.59 | 7.68 | +0.64 [+0.28, +0.84] | 2026-12-10 |
| =11 | `bonsai2.5-27b-pq2` | Splash | dense | 11.14 @2x | 10.58-12.31 | 10.29 | +0.43 [+0.06, +0.69] | 2026-12-11 |
| 13 | `nemotron-3.5-super-mlx` | Ollama | hybrid MoE | 9.67 @1x | 9.06-10.29 | 9.67 | +0.57 [+0.20, +0.80] | 2026-12-11 |
| 14 | `qwen3.8-27b-splash` | LM Studio | dense | 8.61 @1x | 8.50-8.73 | 8.61 | +0.79 [+0.44, +0.94] | 2026-12-11 |
| 15 | `nemotron-3.5-bolt-74b-a9b-q3kxl` | Ollama | hybrid MoE | 6.95 @1x | 5.89-8.00 | 6.95 | +0.21 [-0.15, +0.53] | 2026-12-11 |

Not ranked:

| Profile | Runtime | Sessions/h | Why |
| -- | -- | --: | -- |
| `qwen3.6-35b-a3b-mlx` | LM Studio | 16.05 @1x | measured under audit-v2; re-measure |
| `qwen3.8-27b-mlx` | LM Studio | -- | Capability Check failed (clean_rate) |
| `mimo-v2.6-flash-q2ks` | Ollama | 5.38 @1x | measured under audit-v2; re-measure |
| `ornith1.5-122b` | Splash | 11.87 @1x | Capability Check failed (clean_rate) |

<details>
<summary>Model, operating point and completed sessions</summary>

| Profile | Model | Engine | Context | Slots | KV pool | Complete |
| -- | -- | -- | --: | --: | --: | -- |
| `qwen3.6-35b-a3b` | `mlx-community/Qwen3.6-35B-A3B-4bit` | Splash | 262,144 | 4 | 4,382,720 | 1x 6/8, 2x 12/12, 4x 12/12 |
| `qwen4-35b-a3b` | `unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_M` | Splash | 1,048,576 | 4 | 3,719,168 | 1x 12/12, 2x 8/8 |
| `flint-gguf` | `unsloth/flint-GGUF:UD-Q4_K_XL` | Splash | 262,144 | 4 | 2,810,272 | 1x 12/12, 2x 12/12, 4x 12/12 |
| `qwen3.6-35b-a3b-splash` | `qwen3.6-35b-a3b-splash` | Splash | 262,144 | 1 | 262,144 | 6/8 |
| `ornith1.5-35b-a3b` | `ornith-ai/Ornith-1.5-35B-A3B-MLX-4bit` | Splash | 262,144 | 4 | 4,472,832 | 1x 8/8, 2x 12/12 |
| `clover-35b-a3b` | `clover-35b-a3b` | Kapitsa, Metal | 262,144 | 4 | 4,367,951 | 1x 7/8, 2x 11/12, 4x 6/8 |
| `inkling-2-mini` | `unsloth/Inkling-2-Mini-GGUF:UD-Q4_K_M` | Splash | 262,144 | 4 | 2,859,872 | 1x 9/12, 2x 10/12, 4x 6/8 |
| `nemotron-3.5-lightning-30b-mlx` | `nemotron-3.5-lightning:30b-a3b-mlx` | MLX | 262,144 | 1 | 262,144 allocated | 9/12 |
| `qwen3.8-flash-next-iq3s` | `ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF:IQ3_S` | Splash | 262,144 | 4 | 3,293,184 | 1x 8/8, 2x 12/12 |
| `muse-glimmer-30b-mlx` | `muse-glimmer:30b-mlx` | MLX | 131,072 | 1 | 131,072 allocated | 8/8 |
| `qwen3.8-27b` | `mlx-community/Qwen3.8-27B-4bit` | Splash | 262,144 | 4 | 1,425,408 | 1x 8/8, 2x 12/12, 4x 12/12 |
| `bonsai2.5-27b-pq2` | `prism-ml/Ternary-Bonsai-2.5-27B-GGUF:PQ2_0` | Splash | 262,144 | 4 | 1,683,456 | 1x 8/8, 2x 12/12 |
| `nemotron-3.5-super-mlx` | `nemotron-3.5-super:120b-a12b-nvfp4` | MLX | 524,288 | 1 | 524,288 allocated | 8/8 |
| `qwen3.8-27b-splash` | `qwen3.8-27b-splash` | Splash | 262,144 | 1 | 262,144 | 8/8 |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | `nemotron-3.5-bolt:74b-a9b-q3kxl` | llama.cpp | 262,144 | 1 | 262,144 allocated | 8/8 |
| `qwen3.6-35b-a3b-mlx` | `qwen3.6-35b-a3b-mlx` | MLX | 262,144 | 4 | 1,048,576 | 1x 2/2, 2x 3/4 |
| `mimo-v2.6-flash-q2ks` | `mimo-v2.6-flash:q2_k_s` | llama.cpp | 262,144 | 1 | 262,144 allocated | 2/2 |
| `ornith1.5-122b` | `ornith-ai/Ornith-1.5-122B-MLX-4bit` | Splash | 262,144 | 4 | 1,974,272 | 1x 2/2, 2x 4/4 |

</details>

<details>
<summary>Rates at one stream</summary>

| Profile | Out tok/session | Prefill tok/s | Report decode tok/s | pp512 / tg128 |
| -- | --: | --: | --: | -- |
| `qwen3.6-35b-a3b` | 13,474 | 3,647.7 | 249.5 | 6,785 / 480.8 |
| `qwen4-35b-a3b` | 21,144 | 4,299.2 | 208.8 | 4,279 / 258.7 |
| `flint-gguf` | 26,684 | 2,815.3 | 230.7 | 5,254 / 285.5 |
| `qwen3.6-35b-a3b-splash` | 12,506 | -- | 205.3 | 3,722 / 405.6 |
| `ornith1.5-35b-a3b` | 28,056 | 3,929.4 | 258.6 | 6,565 / 348.5 |
| `clover-35b-a3b` | 12,609 | 2,649.3 | 136.3 | -- |
| `inkling-2-mini` | 15,434 | 2,218.2 | 147.6 | 2,990 / 154.2 |
| `nemotron-3.5-lightning-30b-mlx` | 18,920 | 2,949.4 | 149.4 | 3,343 / 175.3 |
| `qwen3.8-flash-next-iq3s` | 22,252 | 2,086.9 | 144.9 | 2,290 / 244.1 |
| `muse-glimmer-30b-mlx` | 9,157 | 699.6 | 53.9 | -- |
| `qwen3.8-27b` | 36,110 | 979.8 | 97.0 | 1,463 / 149.5 |
| `bonsai2.5-27b-pq2` | 36,535 | 753.6 | 139.4 | 1,066 / 216.7 |
| `nemotron-3.5-super-mlx` | 18,848 | 991.9 | 61.2 | -- |
| `qwen3.8-27b-splash` | 23,960 | -- | 79.2 | -- |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | 16,850 | 908.8 | 38.1 | -- |
| `qwen3.6-35b-a3b-mlx` | 4,440 | -- | 71.6 | 2,754 / 148.8 |
| `mimo-v2.6-flash-q2ks` | 3,663 | 316.0 | 23.5 | -- |
| `ornith1.5-122b` | 6,254 | 744.2 | 73.5 | 1,807 / 170.1 |

</details>

<details>
<summary>Session JSON per row</summary>

| Profile | Session JSON |
| -- | -- |
| `qwen3.6-35b-a3b` | `20261210T115204.441625+0000_splash_qwen3-6-35b-a3b_session.json` |
| `qwen4-35b-a3b` | `20261210T055251.566738+0000_splash_qwen4-35b-a3b_session.json` |
| `flint-gguf` | `20261210T125653.377566+0000_splash_flint-gguf_session.json` |
| `qwen3.6-35b-a3b-splash` | `20261211T120945.965824+0000_lmstudio_qwen3-6-35b-a3b-splash_session.json` |
| `ornith1.5-35b-a3b` | `20261210T065959.812624+0000_splash_ornith1-5-35b-a3b_session.json` |
| `clover-35b-a3b` | `20261211T141006.001206+0000_kapitsa_clover-35b-a3b_session.json` |
| `inkling-2-mini` | `20261210T102112.627909+0000_splash_inkling-2-mini_session.json` |
| `nemotron-3.5-lightning-30b-mlx` | `20261211T054219.416865+0000_ollama_nemotron-3-5-lightning-30b-mlx_session.json` |
| `qwen3.8-flash-next-iq3s` | `20261210T083445.704322+0000_splash_qwen3-8-flash-next-iq3s_session.json` |
| `muse-glimmer-30b-mlx` | `20261211T061910.708098+0000_ollama_muse-glimmer-30b-mlx_session.json` |
| `qwen3.8-27b` | `20261210T151155.839283+0000_splash_qwen3-8-27b_session.json` |
| `bonsai2.5-27b-pq2` | `20261211T022553.822915+0000_splash_bonsai2-5-27b-pq2_session.json` |
| `nemotron-3.5-super-mlx` | `20261211T075111.669164+0000_ollama_nemotron-3-5-super-mlx_session.json` |
| `qwen3.8-27b-splash` | `20261211T125826.718844+0000_lmstudio_qwen3-8-27b-splash_session.json` |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | `20261211T104551.080273+0000_ollama_nemotron-3-5-bolt-74b-a9b-q3kxl_session.json` |
| `qwen3.6-35b-a3b-mlx` | `20261125T013213.017922+0000_lmstudio_qwen3-6-35b-a3b-mlx_session.json` |
| `mimo-v2.6-flash-q2ks` | `20261203T114800.576260+0000_ollama_mimo-v2-6-flash-q2ks_session.json` |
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
  noncanonical by design. It has no v4 session: LM Studio had selected
  mlx-llm 1.16.0 over the pinned 1.14.0, which returns exact counts, and
  the allowance failed its warmup.
- Ollama `mimo-v2.6-flash-q2ks` has no v4 session: it held 4-6 GiB
  available through its first session's decode and crossed the 4 GiB
  memory guard.

Sessions, by runtime: Splash 1.8.0 on 2026-12-10/11, ds4 `0aaea5a` on
2026-12-10, Ollama 0.40.19, LM Studio 0.4.25+1 (Splash engine 1.3.0) and
Kapitsa 0.2.36 on 2026-12-11, vLLM-Metal 0.31.0 on 2026-12-11/12, all on
llm-audit-bench 4.0.0 and macOS 27.2.1.

## Interactive profiles

Served for interactive agentic sessions, never ranked for audits. ds4's
decode measurements are in [ds4/BENCHMARKS.md](../../ds4/BENCHMARKS.md).

<!-- results:interactive -->

| Profile | Runtime | Tier | Sessions/h by streams | Measured |
| -- | -- | -- | -- | -- |
| `glm5.3-flash-q2` | ds4 | MoE | 1x 4.86 | 2026-11-26 |
| `qwen3.8-flash-next-q4` | ds4 | MoE | 1x 7.80 | 2026-12-10 |
| `gemma4-26b-mlx` | Ollama | MoE | 1x 24.02 | 2026-12-02 |
| `granite4.2-30b-4bit` | vLLM-Metal | dense | 1x 1.08, 2x 1.63 | 2026-12-11 |

<details>
<summary>Model, operating point and completed sessions</summary>

| Profile | Model | Engine | Context | Slots | KV pool | Complete |
| -- | -- | -- | --: | --: | --: | -- |
| `glm5.3-flash-q2` | `glm-5.3-flash` | ds4, Metal | 262,144 | 1 | 262,144 | 2/2 |
| `qwen3.8-flash-next-q4` | `qwen3.8-flash-next` | ds4, Metal | 524,288 | 1 | 524,288 | 8/8 |
| `gemma4-26b-mlx` | `gemma4:26b-nvfp4` | MLX | 262,144 | 1 | 262,144 allocated | 3/3 |
| `granite4.2-30b-4bit` | `granite-4.2-30b-mlx` | vLLM, MLX | 131,072 | 5 | 331,584 | 1x 7/8, 2x 11/12 |

</details>

<details>
<summary>Rates at one stream</summary>

| Profile | Out tok/session | Prefill tok/s | Report decode tok/s | pp512 / tg128 |
| -- | --: | --: | --: | -- |
| `glm5.3-flash-q2` | 2,558 | 365.6 | 26.9 | 352 / 35.1 |
| `qwen3.8-flash-next-q4` | 24,414 | 1,247.1 | 65.8 | -- |
| `gemma4-26b-mlx` | 2,168 | 1,705.0 | 34.0 | -- |
| `granite4.2-30b-4bit` | 33,708 | 356.2 | 11.3 | 853 / 30.4 |

</details>

<details>
<summary>Session JSON per row</summary>

| Profile | Session JSON |
| -- | -- |
| `glm5.3-flash-q2` | `20261126T215646.522189+0000_ds4_glm5-3-flash-q2_session.json` |
| `qwen3.8-flash-next-q4` | `20261210T222708.608919+0000_ds4_qwen3-8-flash-next-q4_session.json` |
| `gemma4-26b-mlx` | `20261202T120240.585259+0000_ollama_gemma4-26b-mlx_session.json` |
| `granite4.2-30b-4bit` | `20261211T154618.571737+0000_vllm-metal_granite4-2-30b-4bit_session.json` |

</details>

<!-- /results:interactive -->

- `qwen3.8-flash-next-q4` on ds4 runs at 524,288 (YaRN); 76-81% of each
  session's prompt tokens come from cache, against about 90% on Splash,
  because ds4 cannot rewind its live state to a shared prefix.
- ds4 `deepseek-v4-flash-q2` and `deepseek-v4.1-flash-q2` have no
  session; their capability rows are below.
- `glm5.3-flash-q2` and `gemma4-26b-mlx` rates are AuditBench v3 sessions
  (2026-11-26 and 2026-12-02), not comparable with the v4 rows. GLM failed
  its v4-campaign Capability Check, and every v4 run of gemma4 ended when a
  runaway session outgrew the 262,144 context.
- `granite4.2-30b-4bit` is interactive because it is too slow for audit
  work on this hardware.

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
| Ollama | `muse-glimmer-30b-mlx` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Ollama | `nemotron-3.5-bolt-74b-a9b-q3kxl` | passed | 33 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Ollama | `nemotron-3.5-lightning-30b-mlx` | passed | 34 of 36; fitness 8 of 8 | none | sound 6 of 8 |
| Ollama | `nemotron-3.5-super-mlx` | passed | 35 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `bonsai2.5-27b-pq2` | passed | 33 of 36; fitness 8 of 8 | none | sound 7 of 8 |
| Splash | `flint-gguf` | passed | 35 of 36; fitness 7 of 8 | thinking off untested | sound 7 of 7 |
| Splash | `inkling-2-mini` | passed | 36 of 36; fitness 8 of 8 | thinking off untested | sound 8 of 8 |
| Splash | `ornith1.5-35b-a3b` | passed | 34 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `qwen3.6-35b-a3b` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `qwen3.8-27b` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `qwen3.8-flash-next-iq3s` | passed | 36 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `qwen4-35b-a3b` | passed | 34 of 36; fitness 7 of 8 | none | sound 7 of 7 |
| LM Studio | `qwen3.6-35b-a3b-mlx` | passed | 36 of 36; fitness 8 of 8 | thinking off untested; schema ignored (broken) | sound 8 of 8 |
| LM Studio | `qwen3.8-27b-mlx` | failed (clean_rate) | 24 of 31; fitness 7 of 8 | thinking off untested; schema ignored (broken) | not scored |
| Ollama | `mimo-v2.6-flash-q2ks` | passed | 33 of 36; fitness 8 of 8 | none | sound 8 of 8 |
| Splash | `ornith1.5-122b` | failed (clean_rate) | 15 of 19; fitness 8 of 8 | none | not scored |
| ds4 | `qwen3.8-flash-next-q4` | passed | 36 of 36; fitness 8 of 8 | schema ignored (broken) | +0.64 [+0.28, +0.85]; sound 8 of 8 |
| vLLM-Metal | `granite4.2-30b-4bit` | passed | 36 of 36; fitness 8 of 8 | none | +0.57 [+0.21, +0.79]; sound 8 of 8 |
| ds4 | `deepseek-v4-flash-q2` | passed | 33 of 36; fitness 7 of 8 | schema ignored (broken) | +0.71 [+0.36, +0.89]; sound 6 of 7 |
| ds4 | `deepseek-v4.1-flash-q2` | passed | 34 of 36; fitness 8 of 8 | schema ignored (broken) | +0.71 [+0.36, +0.89]; sound 8 of 8 |
| ds4 | `glm5.3-flash-q2` | failed (clean_rate) | 25 of 29; fitness 7 of 8 | schema ignored (broken) | not scored |
| Ollama | `gemma4-26b-mlx` | passed | 36 of 36; fitness 8 of 8 | schema whitespace_runaway (broken) | +0.64 [+0.28, +0.85]; sound 8 of 8 |

<details>
<summary>Campaign, identity and capability JSON per row</summary>

| Profile | Campaign | Model identity | Measured | Capability JSON |
| -- | -- | -- | -- | -- |
| `clover-35b-a3b` | yes | `4b0402b65e52` | 2026-11-19 | `20261119T160555.416930+0000_kapitsa_clover-35b-a3b.json` |
| `qwen3.6-35b-a3b-splash` | yes | `0f4714b2db37` | 2026-11-25 | `20261125T051058.649609+0000_lmstudio_qwen3-6-35b-a3b-splash.json` |
| `qwen3.8-27b-splash` | yes | `9d27070b71f7` | 2026-11-25 | `20261125T054544.352552+0000_lmstudio_qwen3-8-27b-splash.json` |
| `muse-glimmer-30b-mlx` | yes | `015fa21845be` | 2026-12-02 | `20261202T102416.295438+0000_ollama_muse-glimmer-30b-mlx.json` |
| `nemotron-3.5-bolt-74b-a9b-q3kxl` | yes | `bdeed349c1c2` | 2026-12-02 | `20261202T171047.962888+0000_ollama_nemotron-3-5-bolt-74b-a9b-q3kxl.json` |
| `nemotron-3.5-lightning-30b-mlx` | yes | `d1e17d7dabac` | 2026-12-02 | `20261202T112059.916295+0000_ollama_nemotron-3-5-lightning-30b-mlx.json` |
| `nemotron-3.5-super-mlx` | yes | `aba4cee1e75e` | 2026-12-03 | `20261203T134952.273592+0000_ollama_nemotron-3-5-super-mlx.json` |
| `bonsai2.5-27b-pq2` | yes | `28a7093cc25b` | 2026-12-10 | `20261210T201242.588592+0000_splash_bonsai2-5-27b-pq2.json` |
| `flint-gguf` | yes | `20468edfc38a` | 2026-12-10 | `20261210T125630.532142+0000_splash_flint-gguf.json` |
| `inkling-2-mini` | yes | `8078d149286e` | 2026-12-10 | `20261210T102053.918885+0000_splash_inkling-2-mini.json` |
| `ornith1.5-35b-a3b` | yes | `19504d912fa8` | 2026-12-10 | `20261210T065939.720859+0000_splash_ornith1-5-35b-a3b.json` |
| `qwen3.6-35b-a3b` | yes | `38740b847e4c` | 2026-12-10 | `20261210T115140.481683+0000_splash_qwen3-6-35b-a3b.json` |
| `qwen3.8-27b` | yes | `10c35caafbb8` | 2026-12-10 | `20261210T151124.128232+0000_splash_qwen3-8-27b.json` |
| `qwen3.8-flash-next-iq3s` | yes | `ed59f92082b1` | 2026-12-10 | `20261210T083338.011396+0000_splash_qwen3-8-flash-next-iq3s.json` |
| `qwen4-35b-a3b` | yes | `85a51187d937` | 2026-12-10 | `20261210T055220.683188+0000_splash_qwen4-35b-a3b.json` |
| `qwen3.6-35b-a3b-mlx` | yes | `38740b847e4c` | 2026-11-20 | `20261120T170233.333159+0000_lmstudio_qwen3-6-35b-a3b-mlx.json` |
| `qwen3.8-27b-mlx` | yes | `10c35caafbb8` | 2026-11-20 | `20261120T185445.662511+0000_lmstudio_qwen3-8-27b-mlx.json` |
| `mimo-v2.6-flash-q2ks` | yes | `aecb7b7e21a4` | 2026-12-03 | `20261203T114741.830629+0000_ollama_mimo-v2-6-flash-q2ks.json` |
| `ornith1.5-122b` | yes | `06a57aba4fba` | 2026-12-11 | `20261211T054210.002640+0000_splash_ornith1-5-122b.json` |
| `qwen3.8-flash-next-q4` | yes | `d600fe1a43d2` | 2026-12-10 | `20261210T222659.828612+0000_ds4_qwen3-8-flash-next-q4.json` |
| `granite4.2-30b-4bit` | yes | `d3f143b44006` | 2026-11-19 | `20261119T175225.897910+0000_vllm-metal_granite4-2-30b-4bit.json` |
| `deepseek-v4-flash-q2` | no | `f71f23d552d6` | 2026-11-20 | `20261120T201931.719098+0000_ds4_deepseek-v4-flash-q2.json` |
| `deepseek-v4.1-flash-q2` | no | `9dcee51692e6` | 2026-11-22 | `20261122T023508.810868+0000_ds4_deepseek-v4-1-flash-q2.json` |
| `glm5.3-flash-q2` | yes | `b2fa29d7a6b4` | 2026-12-11 | `20261211T022534.227855+0000_ds4_glm5-3-flash-q2.json` |
| `gemma4-26b-mlx` | yes | `f60799545325` | 2026-12-02 | `20261202T120235.908969+0000_ollama_gemma4-26b-mlx.json` |

</details>

<!-- /results:capability -->

- Splash `ornith1.5-122b` fails on clean rate: four vulnerability answers
  break the verdict format, past the floor, which stops the check after 11
  of 28 cases. Its 35B sibling passes.
- LM Studio `qwen3.8-27b-mlx` fails on clean rate: mlx-llm 1.14.0 crashed
  on a Metal resource limit with four requests in flight.
- ds4 `glm5.3-flash-q2`, with the repository's GLM tool-argument patch,
  fails on clean rate: two runaways, a format and an instruction failure
  stop the check after 21 of 28 cases. Its 2026-11-26 check passed at 33
  of 36. Unpatched ds4 returns every argument as a JSON string (see
  [ds4/BENCHMARKS.md](../../ds4/BENCHMARKS.md#capability-check-v3)).
- Schema enforcement never gates; ds4 has no `response_format`.
