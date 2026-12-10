# The general trimmer on GSS 2d3e025 proofs: `gss-lazy-am-ft` (2026-12-09)

Launched **2026-12-09 14:17:21** (node time) on fataepyc-02, tmux `grid-gss-lazy-am-ft`,
benchlog `/cluster/arthur/benchlogs/gss-lazy-am-ft.fataepyc-02.20261209-141720.log`,
per-instance logs `/cluster/arthur/logs/<ins>.gss.gss-lazy-am-ft.out`, trimnalyser `3368742`
(branch `lad-parity`), checkout `~/trimnalyser-companion-fataepyc-02`:

```
cd ~/trimnalyser-companion-fataepyc-02
CONFIG=gss-lazy-am-ft EXTRA=minmem=500 bash scripts/companion_run.sh ft
# which runs:
./trimnalyser --threads 92,1 solve verif companion=ft allgraphs config=gss-lazy-am-ft \
    stnopl=60 st=600 tt=6000 vt=6000 maxmem=32 rand minmem=500
```

## Why

The paper compares our trimmer with the general VeriPB trimmer (`feature_trimmer`, "ft") over
the instances both certify. That comparison was measured on GSS `1ff87ba` proofs
(`gss-lazy-ft`, September; re-extracted against `gss-lazy-resolv` in `runs-1012/companion`).
The paper's latest GSS is `2d3e025` (the at-most-one of each between-vertex restricted to
N(t) ∪ N(u)), and our trimmer has already run on it (`gss-lazy-am`, fataepyc-05,
2026-11-30, aggregated at `ef0ebd9` into `runs-1203/gss-lazy-am`). Only the ft arm was
missing. This column is that arm, under the orchestrator, limits and admission gate of
every published column (`src/companion.jl`).

## Decisions

- **One key, one node.** `gss-lazy-am-ft` is `gss-lazy-am` in every solver respect
  (`gssbin("2d3e025")`, `_gss_base`), as `gss-lazy-ft` is `gss-lazy`; `parse_config!`
  requires the `-ft` suffix. The run covers all 25,590 instances on fataepyc-02 alone, so
  the instance list is not split and the extraction reads one key, as in September.
  `companion_run.sh` now takes `CONFIG` and `EXTRA` from the environment; its defaults keep
  the September command.
- **Limits** are those stamped on every `gss-lazy-am` row:
  `stnopl=60 st=600 tt=6000 vt=6000 ct=6000 maxmem=32.0 threads=92` (`ct` is unused here).
- **`minmem=500`**, as in `gss-lazy-am` (the September ft column ran at the 100 GB default).
  It only changes when a heavyweight child may start, not what is measured, and it keeps
  92 concurrent 32 GB children within the node's 2 TB.
- **`nocakegate` and the CakePB heap** do not apply: a companion column runs no `resolv`
  and no `cake` stage.
- The companion stage still short-circuits before our trim path on this branch
  (`src/orchestrator.jl`, both drivers), so ft runs whatever our trimmer did.

## Binaries (fataepyc-02, `/scratch/arthur`)

| | sha256 | note |
|---|---|---|
| `glasgow_subgraph_solver_2d3e025` | `50151f143e791a11120692c224a7d6b67554d3e712e725e7616d6224d0aa8991` | the binary `gss-lazy-am` ran (its benchlog on fataepyc-05), copied from 05 through `/cluster/arthur/dist-gss-am/` (with `MANIFEST`) |
| `veripb_ft` | `5e8663ceae5c0540681696f34474971852a4cf47059609d087e752251df03872` | `veripb_ft_fixed2` from `/cluster/arthur/veripb-bug/`, both label fixes |
| `veripb` | `66c300a754e31d71d8c9c861c567f13517f66a0232d6ea57be32ae74b18c011a` | the shared checker, 3.0.2 |

fataepyc-02 still held `veripb_ft_fixed` (`b2b2abe8…`, the label-shadowing bug) as
`veripb_ft`. It is kept beside it as `veripb_ft.fixed1-b2b2abe8`. The benchmark graphs on 02
and 05 have the same md5 over every file. Sysimage rebuilt on 02 with `cluster_env.sh`
sourced (150 s); `GLASGOW_SUBGRAPH_SOLVER_2d3e025` is baked in.

## Smoke test (14:03 to 14:16)

Sixteen instances from `gss-lazy-am`'s certified set at the quartiles of proof size per
family, the largest certified images proof (`cviu11_p39_t44`, 2.1 GB), and one images
instance our trimmer timed out on (`cviu11_p4_t146`), with the full run's arguments plus
`instfile=/cluster/arthur/instfiles/smoke-gss-lazy-am-ft.txt` and a separate proofs
directory (`/scratch/arthur/smoke-gss-lazy-am-ft/`), so no smoke `.done` can make the run
skip an instance. Their smoke blocks stay in the logs, and the run's later block supersedes
them under the last-block rule.

All sixteen `ft TRIM OK`, `ft VERI VERIFIED`. On the eight compared, `inp OPB SIZE` and
`inp PBP SIZE` equal `gss-lazy-am`'s, so ft trims the proof our trimmer trimmed. ft writes no
model (`ft OPB SIZE 0`), as in September.

| instance | input `.pbp` | ft `.pbp` | ft steps | ft time (s) | check (s) |
|---|---|---|---|---|---|
| LVg41g75 | 220 MB | 1.9 MB | 891,685 | 10.1 | 1.8 |
| cviu11_p19_t141 | 373 MB | 79 MB | 5,084,495 | 29.7 | 9.6 |
| cviu11_p9_t75 | 1.43 GB | 261 MB | 19,659,464 | 200.1 | 61.8 |
| cviu11_p39_t44 | 2.11 GB | 333 MB | 28,962,440 | 300.1 | 81.2 |
| cviu11_p4_t146 | 9.6 MB | 1.4 MB | 90,992 | 444.8 | 3.7 |
| mesh11_p5_t89 | 38 MB | 18.5 MB | 150,894 | 11.9 | 4.1 |
| sf_E.18 | 10 MB | 0.12 MB | 26,007 | 14.4 | 27.1 |

## When it finishes

Aggregate with `scripts/aggregate_results.jl` into `/cluster/arthur/m7-1209/gss-lazy-am-ft/`
while the proof tree is on disk, extract the companion feed with the paper's
`scripts/companion_grid_extract.py` (`gss-lazy-am` as the ours arm, copied to
`logs_gss-lazy.csv`), mirror to `~/trimnalyser/runs-1209/companion-am` with a
`MANIFEST.sha256`, and run the paper's `headtohead_recompute.py` on it.

## Outcome (2026-12-10)

Finished 2026-12-10 00:49 (37,957 s, 25,590 instances). 20,161 solved, 1,002 solver
timeouts, 4 solver memory kills; 20,040 `ft verified`, 1 `ft memout` logged, no VeriPB
rejection and no ft timeout. Memory kills of the trim stage are on instances where our
trimmer was also killed in `gss-lazy-am`.

Aggregated into `/cluster/arthur/m7-1209/gss-lazy-am-ft/cluster_results.csv` (2026-12-10, at
`3368742`, proof tree on disk), and the feed extracted with `gss-lazy-am` as the ours arm into
`/cluster/arthur/m7-1209/companion-am/`; local mirror `~/trimnalyser/runs-1209/` (README,
`MANIFEST.sha256`). The feed's guards pass: the original proof has the same size in both arms
on every instance. `headtohead_recompute.py`, seven families, the 19,427 instances both
trimmers certify: elaborated proof 2.32 times smaller than ft's, certificate 10.0, our trim
4.93 times as long, solve to check 2.00 (lazy `1ff87ba` gave 1.86 / 11.5 / 4.7 / 2.07 on the
15,467 of four families). ft certifies 613 instances ours does not (339 images, 230 LV),
against 4,608 on lazy; ours certifies 5 that ft does not.
