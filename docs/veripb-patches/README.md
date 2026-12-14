# Two fixes to the general VeriPB trimmer

The paper's comparison with the general trimmer (Adame et al., *Trimming Pseudo-Boolean
Proofs*, FMCAD '26) ran it from a development revision of VeriPB's trimmer branch
(`feature_trimmer`, `e98c4a31`), with the two fixes below. Without them it rejected some
Glasgow Subgraph Solver proofs at parse time, and wrote trimmed proofs that VeriPB rejected
for others.

| fix | what goes wrong without it | described in |
|---|---|---|
| ia-hint labels | a label that a proof step introduces cannot be used as a hint (`... : @label`): the proof is rejected at parse time | [`../veripb-trimmer-label-bug.md`](../veripb-trimmer-label-bug.md) |
| lazy label shadowing | a `pol` line that re-defines the label it uses (`@a pol @a ... +`) is re-read lazily with the new binding, and the trimmed proof refers to a constraint that does not exist | [`../veripb-trimmer-label-shadowing-bug.md`](../veripb-trimmer-label-shadowing-bug.md) |

## The patches

The public version of the general trimmer is the artefact of the FMCAD '26 paper,
<https://doi.org/10.5281/zenodo.20136181> (VeriPB trimmer at tag `FMCAD2026-trimming`,
`958f1d20`). Use the `artefact-` patches with it.

| file | base |
|---|---|
| `artefact-01-ia-hint-labels.patch` | the artefact |
| `artefact-02-ia-hint-and-lazy-label-shadowing.patch` | the artefact |
| `01-ia-hint-labels.patch` | `e98c4a31`, the revision the paper measured |
| `02-ia-hint-and-lazy-label-shadowing.patch` | `e98c4a31`, the revision the paper measured |

The second patch of each pair contains the first: apply it alone. The two pairs make the
same changes; they differ only in the surrounding code.

## Test

`test/model.opb` with `test/hint-label.pbp` exercises the first fix, and with
`test/shadowed-label.pbp` the second. Both proofs verify with `veripb check`.

```
veripb trim test/model.opb test/hint-label.pbp -e out.pbp && veripb check test/model.opb out.pbp
veripb trim test/model.opb test/shadowed-label.pbp -e out.pbp && veripb check test/model.opb out.pbp
```

With the artefact as published, the first `trim` fails with ``The label `@d1` is not
assigned to a constraint ID``, and the second writes `pol 4 3 +` against a three-constraint
model, which `check` rejects (``Accessing the database out of bound with index 4``). With
`artefact-02-...patch` applied, both trimmed proofs verify, and so do the trimmed proofs of
the two Glasgow proofs of the restricted at-most-one example.
