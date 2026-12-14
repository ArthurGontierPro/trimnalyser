# Two fixes to the general VeriPB trimmer

The paper's comparison with the general trimmer (Adame et al., *Trimming Pseudo-Boolean
Proofs*, FMCAD '26) ran it from the `feature_trimmer` branch of VeriPB at the development
revision `e98c4a31`, with the two fixes below. Without them it rejected some Glasgow
Subgraph Solver proofs at parse time, and wrote trimmed proofs that VeriPB rejected for
others.

| file | fixes | described in |
|---|---|---|
| `01-ia-hint-labels.patch` | a label that a proof step introduces could not be used as an `ia` hint (`... : @label`) | [`../veripb-trimmer-label-bug.md`](../veripb-trimmer-label-bug.md) |
| `02-ia-hint-and-lazy-label-shadowing.patch` | the fix above, and a lazily re-parsed `pol` line resolving a label to the binding that the line itself creates (`@a pol ... @a + s`) | [`../veripb-trimmer-label-shadowing-bug.md`](../veripb-trimmer-label-shadowing-bug.md) |

Both patches are against `e98c4a31`. The second one contains the first: apply it alone to
build the trimmer the paper measured with.

The public version of the general trimmer is the artefact of the FMCAD '26 paper,
<https://doi.org/10.5281/zenodo.20136181> (May 2026), which is older than `e98c4a31`. We
have not checked that the patches apply to it unchanged.
