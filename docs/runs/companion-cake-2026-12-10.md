# The general trimmer certified by CakePB: `gss-lazy-am-cake-ft` and `lad-parity-cake-ft` (2026-12-10)

Rerun of the two general-trimmer columns of 2026-12-09 (`companion-am-2026-12-09.md`,
`companion-lad-2026-12-09.md`) with CakePB in place of VeriPB as the checker of ft's output.
trimnalyser `c6e1332` (branch `lad-parity`), aggregated at `a9776b2`.

| key | node | launched (node time) | benchlog | wall |
|---|---|---|---|---|
| `gss-lazy-am-cake-ft` | fataepyc-02, checkout `~/trimnalyser-companion-fataepyc-02`, tmux `grid-gss-cake-ft` | 2026-12-10 14:27:48 | `gss-lazy-am-cake-ft.fataepyc-02.20261210-142747.log` | 39,306 s, ended 2026-12-11 01:22 |
| `lad-parity-cake-ft`, bio | fataepyc-03, `/scratch/arthur/trimnalyser-ladft-bio` (symmetrised graphs) | 2026-12-10 14:28:35 | `lad-parity-cake-ft-bio.fataepyc-03.20261210-142834.log` | 80 s |
| `lad-parity-cake-ft`, the rest | fataepyc-03, `/scratch/arthur/trimnalyser-ladft` | 2026-12-10 14:29:57 | `lad-parity-cake-ft.fataepyc-03.20261210-142956.log` | 42,120 s, ended 2026-12-11 02:11 |

Benchlogs in `/cluster/arthur/benchlogs/`, the LAD launcher is `.launch-lad-parity-cake-ft.sh`
there, per-instance logs `/cluster/arthur/logs/<ins>.gss.gss-lazy-am-cake-ft.out` and
`<ins>.lad.lad-parity-cake-ft.out`.

```
# GSS, from the checkout:
CONFIG=gss-lazy-am-cake-ft EXTRA=minmem=500 bash scripts/companion_run.sh ft
# LAD, each list from its checkout (the launcher):
LAD_SOLVER=/scratch/arthur/lad_parity CONFIG=lad-parity-cake-ft EXTRA="minmem=500 mindisk=3000" \
  INSTFILE=<list> bash scripts/companion_run.sh ft
# which run:
./trimnalyser --threads 92,1 solve verif companion=ft [allgraphs | instfile=<list>] config=<key> \
    stnopl=60 st=600 tt=6000 vt=6000 maxmem=32 rand minmem=500 [mindisk=3000]
```

## Why

In the paper's pipeline (`fig:pipeline`) VeriPB elaborates and CakePB certifies. ft trims and
elaborates in one pass, so it replaces VeriPB's step, and CakePB must check its output as it
checks ours. The 2026-12-09 columns re-checked ft's output with VeriPB, which is not the
pipeline's checker, so the general trimmer had no CakePB verdict and no CakePB time.
`companion_check` (`src/companion.jl`) now runs `cake_pb <model> <ft.pbp>` exactly as
`certify()` runs it on ours. ft writes no model, so the model is the original `.opb`.

## Decisions

- **New keys**, so the VeriPB columns of 2026-12-09 and their logs stay intact. Each is its
  `-ft` key in every solver respect.
- **Same CakePB as our arm.** `cake_pb` sha256 `5948bd58…4609b72` (cakepb-dev `c41ce52`), the
  same on 02, 03 and 05, heap and stack from `maxmem` (`--CML_HEAP_SIZE=28672
  --CML_STACK_SIZE=4096`), `ct` defaulting to `vt` = 6,000 s, verdict from `s VERIFIED` on
  stdout. Logged as `ft CAKE <STATUS>`, `ft CAKE TIME` to the hundredth and `ft CAKE
  EXHAUSTED <heap|stack>`. Our arm's `cake smol TIME` is whole seconds, as published.
- **No VeriPB check of ft's output** (AG: VeriPB's trimmer branch replaces VeriPB in the first
  line of the pipeline).
- **Sentinels reused.** The proof directories were seeded with the `.sat`, `.timeout600`,
  `.timeout60` and `.memout32` of the `-ft` runs, and not with `.done` (everything would be
  skipped) or `.err` (an `OOM at` in it books the instance as a solve memout, and the
  aggregator would attribute it to this run). The `.memout32` include the ft-trim memouts
  (81 GSS, 229 LAD) and the VeriPB memouts on ft's output (1 GSS, 13 LAD), on AG's ground that
  VeriPB always uses less memory than CakePB. **A skipped instance writes no log under the
  new key**: 4,988 GSS instances (3,900 SAT, 1,002 solve timeouts, 86 memouts) and 4,221 LAD
  ones (3,925, 54, 242) have no row in either key's CSV, so they count as not certified by
  ft. The `.timeout60` skip nothing, because the skip rule compares a timeout with `st`, not
  `stnopl`, so those 523 and 404 non-logging solves were redone.
- **Limits and gates** are those of the `-ft` columns.

## Binaries

| | sha256 | nodes |
|---|---|---|
| `cake_pb` | `5948bd588d33a48dffa768b82d798aaae859f61aedfab767fb55ff3ff4609b72` | 02, 03 |
| `veripb_ft` (= `veripb_ft_fixed2`) | `5e8663ceae5c0540681696f34474971852a4cf47059609d087e752251df03872` | 02, 03 |
| `veripb` (3.0.2, not called by the stage) | `66c300a754e31d71d8c9c861c567f13517f66a0232d6ea57be32ae74b18c011a` | 02, 03 |
| `glasgow_subgraph_solver_2d3e025` | `50151f143e791a11120692c224a7d6b67554d3e712e725e7616d6224d0aa8991` | 02 |
| `lad_parity` | `dac807ebff35bbd9fded8aeb6bfee05d8cb269fef60d6ae359e88e6f2642e3e3` | 03 |

The three sysimages were rebuilt at `c6e1332` before the launch.

## Smoke test

The smoke instances of 2026-12-09, into `/scratch/arthur/smoke-gss-cake-ft/` and
`smoke-lad-cake-ft{,-bio}/` on the nodes. CakePB accepted ft's output on the first bio, LV and
meshes instances, which shows it reads the elaborated format of ft's branch. The smoke test was
stopped at AG's request before the large images instances finished, and the full runs started.
Its blocks stay in the logs of 16 instances per key (`nblocks` 2), superseded by the run's
block under the last-block rule.

## Outcome

Counted from the last block of every log of each key (the feed extraction below).

| | GSS `2d3e025` | LAD |
|---|---|---|
| logs under the key | 20,602 | 21,369 |
| ft trim OK / timeout / memout | 20,023 / 42 / 0 | 20,890 / 67 / 1 |
| **ft CAKE VERIFIED** | **19,929** | **20,553** (6,657 bio) |
| ft CAKE MEMOUT (all `heap`) / TIMEOUT / FAILED | 94 / 0 / 0 | 324 / 13 / 0 |
| ft VERIFIED by VeriPB on 2026-12-09 | 20,040 | 20,889 |
| ours, `cake smol VERIFIED` (`gss-lazy-am`, `lad-parity`) | 19,431 | 20,223 |
| both certified by CakePB | 19,345 | 19,908 |
| ft only / ours only | 584 / 86 | 645 / 315 |

CakePB rejects no ft certificate. The loss against the VeriPB columns is CakePB's heap.
**ft certificates whose original model is above about 1.6 GB exhaust the 28 GB heap.** No
memout has a model below 1.57 GB, and no verified certificate one above 1.66 GB: the memouts
have models from 1.57 to 11.98 GB on GSS (median 2.5 GB) and 1.58 to 12.26 GB on LAD, the
largest model CakePB accepted is 1.55 GB on GSS and 1.66 GB on LAD. They are LV (83 GSS, 313
LAD) and scalefree (11 each), and CakePB runs at least 14 minutes before it dies (median 17
minutes on GSS, 24 on LAD). ft does not trim the model, so CakePB reads the whole of it. Our trimmed certificate
passes CakePB on 77 of the 94 GSS instances and 272 of the 324 LAD ones, and our arm has no
CakePB verdict on the others. The 13 LAD timeouts are LV certificates with models from 0.9 to 1.5 GB,
none of which our arm certifies either.

ft's CakePB time on the certificates it passes: median 16 s on both solvers, 777,000 s in total
on GSS and 1,168,000 s on LAD.

**Differences with the 2026-12-09 columns that are not CakePB** are run-to-run noise at the
limits: on GSS, 13 logging
solves that took 568 to 598 s on 2026-12-09 timed out at 600 s, and 4 ft trims that took 5,600
to 5,950 s timed out at 6,000 s. On LAD, 6 ft trims that timed out on 2026-12-09 finished
(3,700 to 5,800 s) and were certified, 7 went the other way, and one trim ran out of memory at
259 s after succeeding in 234 s. The original proof has the same size as in the `-ft` column
and in our arm on every instance (`inp PBP SIZE`).

## Aggregation and feeds

All in `/cluster/arthur/m7-1210/`, mirrored to `~/trimnalyser/runs-1210/` (README,
`MANIFEST.sha256`).

- `gss-lazy-am-cake-ft/cluster_results.csv` and `lad-parity-cake-ft/cluster_results.csv`:
  `scripts/aggregate_results.jl` at `a9776b2`, which adds `ft_cake_status`, `ft_cake_time`
  and `ft_cake_exhausted` (and their `tb_` twins) as the last columns. GSS on fataepyc-02,
  LAD on fataepyc-03, each from a node-local symlink farm of its key's logs, proof tree on
  disk. `run.sh` and `aggregate.log` beside each.
- `companion-am/` and `companion-lad/`: the companion feeds, extracted in one pass by
  `m7-1210/companion_grid_extract.py` (`extract.sh`, `extract.log`) from the four keys
  `gss-lazy-am gss-lazy-am-cake-ft lad-parity lad-parity-cake-ft`, with the same file-name
  copies as on 2026-12-09 (`logs_gss-lazy.csv` = ours, `logs_gss-lazy-ft.csv` = ft,
  `logs_gss-lazy-tb.csv` header only). The extractor is the paper's, sha256 `774fb087…`
  plus nine keys (sha256 `2ef77b26…`): `ft CAKE`, `ft CAKE TIME`, `ft CAKE EXHAUSTED` into
  `arm_cake`, `arm_cake_time`, `arm_cake_exhausted`, and our arm's `cake full|smol`,
  `cake full|smol TIME` and `EXHAUSTED` into `cake_full`, `cake_smol`, `cake_full_time`,
  `cake_smol_time` and the two `_exhausted`. Our arms re-extracted this way are identical to
  the 2026-12-09 feeds on every column those had, and still ran on one host (fataepyc-05).

`companion_grid.py` reads `arm_veri`/`arm_veri_time` for ft and `veri_smol`/`veri_smol_time`
for ours, so on these feeds it must read `arm_cake`/`arm_cake_time` and
`cake_smol`/`cake_smol_time` instead, or ft certifies nothing. A missing ft row (a skipped
instance) is already "no record" there.
