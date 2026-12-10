# The general trimmer on LAD's proofs: `lad-parity-ft` (2026-12-09), and the archive of `lad-parity`

Launched **2026-12-09 15:49:49** (node time) on fataepyc-03, tmux `grid-lad-parity-ft`, by
`/cluster/arthur/benchlogs/.launch-lad-parity-ft.sh`, trimnalyser `f113b82` (branch
`lad-parity`), per-instance logs `/cluster/arthur/logs/<ins>.lad.lad-parity-ft.out`. Two
lists under one key, one after the other, as `lad-parity` ran:

| list | checkout (node-local) | graphs baked in the sysimage | benchlog |
|---|---|---|---|
| bio, 9,303 (`instfiles/lad_parity_bio.txt`) | `/scratch/arthur/trimnalyser-ladft-bio` | `/scratch/arthur/newSIPsym/` (the 136 symmetrised bio graphs) | `lad-parity-ft-bio.fataepyc-03.20261209-154949.log` |
| the rest, 16,287 (`instfiles/lad_parity_nonbio.txt`) | `/scratch/arthur/trimnalyser-ladft` | `/scratch/arthur/newSIPbenchmarks/` | `lad-parity-ft.fataepyc-03.20261209-155018.log` |

```
# each list, from its checkout:
LAD_SOLVER=/scratch/arthur/lad_parity CONFIG=lad-parity-ft EXTRA="minmem=500 mindisk=3000" \
  INSTFILE=<list> bash scripts/companion_run.sh ft
# which runs:
./trimnalyser --threads 92,1 solve verif companion=ft instfile=<list> config=lad-parity-ft \
    stnopl=60 st=600 tt=6000 vt=6000 maxmem=32 rand minmem=500 mindisk=3000
```

## Why

The head-to-head with the general trimmer on GSS `2d3e025` proofs (`gss-lazy-am-ft`,
`companion-am-2026-12-09.md`) has a LAD counterpart. This is ft on the proofs of
`lad-parity`, the LAD column the paper reads (LAD `dc864cf`, our proof logging, `-f 0 -c 0
-n`). Our trimmer's arm is `lad-parity` itself, which has `cake_smol_elab_size` on all
20,223 certified instances.

## Decisions

- **Key `lad-parity-ft`**, `lad-parity` in every solver respect (`ladsolverpath`, the same
  flags), the binary `$LAD_SOLVER=/scratch/arthur/lad_parity` (sha256 `dac807eb…`, from
  `/cluster/arthur/dist-lad-parity/`).
- **Two lists and two checkouts.** bio must read the symmetrised graphs (LAD `-P` refuses
  directed input), the graph root is baked into the sysimage, and `allgraphs` drops bio
  for every `lad-*` key. So `companion_run.sh` takes `INSTFILE` (`f113b82`), and each list
  has its own node-local checkout and sysimage. Neither shares a sysimage with the
  `gss-lazy-am-ft` run on fataepyc-02, whose checkout is on NFS.
- **Sequential**, bio first, so neither list's ft times run under the other's load.
- **Limits** are `lad-parity`'s (`stnopl=60 st=600 tt=6000 vt=6000 maxmem=32`, 92 threads)
  and its admission gates (`minmem=500 mindisk=3000`). `nocakegate` does not apply.

## Binaries (fataepyc-03, `/scratch/arthur`)

| | sha256 |
|---|---|
| `lad_parity` | `dac807ebff35bbd9fded8aeb6bfee05d8cb269fef60d6ae359e88e6f2642e3e3` |
| `veripb_ft` (= `veripb_ft_fixed2`) | `5e8663ceae5c0540681696f34474971852a4cf47059609d087e752251df03872` |
| `veripb` | `66c300a754e31d71d8c9c861c567f13517f66a0232d6ea57be32ae74b18c011a` |

03 had no `veripb_ft` before. Its benchmark graphs have the same md5 over every file as
fataepyc-05's, where `lad-parity` ran.

## Smoke test (15:44)

Thirteen non-bio instances (quartiles of proof size per family, the two largest certified
images proofs, and `cviu11_p37_t19`, which our trimmer ran out of memory on) and three bio
ones, from both checkouts, into separate proofs directories. All sixteen `ft TRIM OK`,
`ft VERI VERIFIED`, and all sixteen have the `inp OPB SIZE` and `inp PBP SIZE` of
`lad-parity`, bio included, so ft trims the proof our trimmer trimmed and the bio graphs
are the ones `lad-parity` read. Largest: `cviu11_p1_t69`, 217 MB proof, ft 296 s, 40 MB out.

## First results

bio finished in 27.5 s: 2,646 SAT, 6,657 `ft verified`, exactly the 6,657 instances our
trimmer certifies in `lad-parity`, instance for instance.

## The archive of `lad-parity`

`lad-parity` had never been aggregated (only `labels.csv` and `nodes.csv`, extracted by
hand). On 2026-12-09 it was aggregated from its logs and proof tree into
`/cluster/arthur/m7-1126/lad-parity/cluster_results.csv`; it reproduces the published
20,223 certified. It is archived as `scripts/archive_run.sh` archived the grid, restricted
to the key, in `/cluster/arthur/archive/lad-parity-2026-11-24/` (948 MB): `PROVENANCE.txt`,
`COMPLETION.txt`, `logs.tar.zst` with `logs.list` (the key's 43,023 logs), `benchlogs.tar.zst`
(both benchlogs, both launchers, the instance lists and the LAD binary), `results.csv`,
`aggregate.log`, `run.sh`, `prooftree.tar.zst` (the proof tree from fataepyc-05: `.err`,
sentinels, `.solverout`), `newSIPsym-and-ladveri-parity.tar.zst` (the symmetrised bio
graphs and the node's working folder), and `MANIFEST.sha256`. Local mirror:
`~/trimnalyser/runs-1126/lad-parity/`.

## Outcome (2026-12-10)

The non-bio list finished on 2026-12-09 at 22:15 (23,110 s, 16,287 instances): 14,550
solved, 54 solver timeouts, 14,232 `ft verified`, 13 `ft memout` and 1 `ft timeout` logged,
no VeriPB rejection. 19 LV instances print LAD's "directed graph, read as undirected" warning
and "proof logging: directed graphs are not supported", as in `lad-parity`. Over both lists,
20,889 `ft verified`.

Aggregated into `/cluster/arthur/m7-1209/lad-parity-ft/cluster_results.csv` (2026-12-10, at
`f113b82` on fataepyc-03, proof tree on disk), and the feed extracted with `lad-parity` as the
ours arm into `/cluster/arthur/m7-1209/companion-lad/` (as `logs_gss-lazy.csv`, the name
`companion_grid.py` reads); local mirror `~/trimnalyser/runs-1209/`. Guards pass.
`headtohead_recompute.py`, seven families, the 20,181 instances both trimmers certify:
elaborated proof 3.01 times smaller than ft's, certificate 17.5, our trim 4.94 times as long,
solve to check 2.74. ft certifies 708 instances ours does not (337 LV, 351 images, 20 meshes);
ours certifies 42 that ft does not (41 LV, where ft ran out of memory).
