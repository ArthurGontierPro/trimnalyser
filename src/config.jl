# ══ Solver configuration grid (M7) ══════════════════════════════════════════════════════
# One entry per column of the paper's appendix tables (tab:configs-gss,
# tab:configs-gss-ablations, tab:configs-lad). `binary` lets configurations that differ
# only by solver revision coexist; `proves` marks the ones that log a proof at all.
struct SolverConfig
    kind   ::String            # "gss" | "lad"
    binary ::String
    flags  ::Vector{String}
    proves ::Bool
end

    # Per-revision binary override: $GLASGOW_SUBGRAPH_SOLVER_<rev>, else the single global.
gssbin(rev) = get(ENV, "GLASGOW_SUBGRAPH_SOLVER_" * rev, sipsolverpath)

const _gss_base = ["--staged", "--no-clique-detection"]

# ══════════════════════════════════════════════════════════════════════════════════════
# WHICH REVISION IS WHICH — read this before adding, re-pinning or quoting a column.
#
# Exactly two Glasgow builds may appear as a proof-logging column of the paper. Both
# carry the NDS proof-witness fix; anything that does not carry it must never reach a
# table, because without it Glasgow emits its neighbourhood-degree-sequence elimination
# lemmas as bare `rup` steps that no checker can replay.
#
#   PAPER COLUMN       REV       BRANCH HEAD                  IS
#   default logging    861a84f   labels-for-analysis          2180663 + NDS fix
#   lazy logging       1ff87ba   lazy-adjacency-relabelled    39ca857 + 4 commits + NDS fix
#                                                             (68b1c9b memory, f75a30e
#                                                              level-collapse, a1c412b,
#                                                              dffc858, then the NDS fix)
#
# The ablation grid varies one switch against `gss-lazy` (1ff87ba), so the ablation
# table's baseline column and tab:configs-gss's lazy column are the SAME measurement.
#
# HISTORICAL — pre-NDS-fix, kept only so old logs stay attributable. Never a paper
# column, never a comparison baseline: 2180663, 39ca857.
# SCAFFOLD — 84f1d3e is 39ca857 + the NDS fix alone. It exists to isolate that fix in an
# A/B and is not a paper column either; the fix's effect is recorded, the arm is done.
#
# Still unfixed anywhere: the @binback witness (Proof::backtrack_from_binary_variables),
# reachable only with clique detection on, so it bites `gss-lazy-cliques` and nothing
# else. Its column reports a real solver limitation, not a broken run.
# ══════════════════════════════════════════════════════════════════════════════════════
const SOLVER_CONFIGS = Dict{String,SolverConfig}(
    # ── tab:configs-gss. The two no-logging columns emit no proof, so the NDS fix cannot
    #    reach them and they stay on 2180663.
    "gss"            => SolverConfig("gss", gssbin("2180663"), String[],                                    false),
    "gss-noclique"   => SolverConfig("gss", gssbin("2180663"), ["--no-clique-detection"],                   false),
    "gss-default"    => SolverConfig("gss", gssbin("861a84f"), _gss_base,                                   true),
    "gss-lazy"       => SolverConfig("gss", gssbin("1ff87ba"), _gss_base,                                   true),
    # Companion trimmer columns. Identical to gss-lazy in every solver respect -- same
    # build, same switches -- because the proof being trimmed must be the same proof. They
    # exist as separate keys only to keep the two runs apart: the key namespaces the proofs
    # directory (node-local, so harmless) and the .out file name in /cluster/arthur/logs,
    # which is SHARED NFS. Two concurrent runs under one key would append their per-run
    # blocks into a single file and each would read the other's as its own last block.
    "gss-lazy-ft"    => SolverConfig("gss", gssbin("1ff87ba"), _gss_base,                                   true),
    "gss-lazy-tb"    => SolverConfig("gss", gssbin("1ff87ba"), _gss_base,                                   true),
    # Resolv arm of the 2026-10 rerun (~/papers/trimnalyser-paper/RERUN-REQUEST.md, arm 2):
    # gss-lazy's build and switches, run with `nocakegate` so the resolv loop recurses on
    # every VeriPB-verified trimmed proof whatever CakePB said. A separate key for the same
    # reason as the companion columns: its blocks must stay out of the published gss-lazy
    # logs, whose LAST block is what every re-aggregation reads.
    "gss-lazy-resolv" => SolverConfig("gss", gssbin("1ff87ba"), _gss_base,                                  true),
    # gss-lazy-resolv with one proof-logging fix and nothing else: the pathg `_eu<u>_s` steps
    # add the at-most-one of each between-vertex restricted to N(t) and N(u) (an `ia` of the
    # full row) instead of the full row, whose |V(T)| literals never cancel and dominated
    # the trimmer's memory on images (2d3e025, GSS branch pathg-restricted-am on 1ff87ba).
    # Same switches and run settings as gss-lazy-resolv (`nocakegate minmem=500`), so the
    # chain shipped -> lazy -> lazy + am reads one change per step.
    "gss-lazy-am"     => SolverConfig("gss", gssbin("2d3e025"), _gss_base,                                  true),
    # Companion column on that proof: gss-lazy-am in every solver respect, as gss-lazy-ft
    # mirrors gss-lazy, so ft trims the proof our trimmer trimmed in gss-lazy-am.
    "gss-lazy-am-ft"  => SolverConfig("gss", gssbin("2d3e025"), _gss_base,                                  true),
    "gss-lazy-am-cake-ft"  => SolverConfig("gss", gssbin("2d3e025"), _gss_base,                                  true),
    # The solver before either change the cone's reading produced: the default-logging
    # build with `--staged` off, so every supplemental graph is built and its justification
    # written before any search, on every instance. `--staged` (build the layer only when a
    # cheap first round fails) was added after AG's early readings and lazy generation after
    # the full one; this column is the "shipped" end of the chain shipped -> staged -> lazy,
    # paired per instance with gss-default (same binary, one switch). Launched 2026-10-17
    # under the resolv arm's settings (`nocakegate minmem=500`, CakePB heap = maxmem).
    "gss-default-nostaged" => SolverConfig("gss", gssbin("861a84f"), ["--no-clique-detection"],              true),
    # ── tab:configs-gss-ablations. One switch each against `gss-lazy`, same binary, so the
    #    baseline column IS gss-lazy and the two tables share it.
    "gss-lazy-nostaged"   => SolverConfig("gss", gssbin("1ff87ba"), ["--no-clique-detection"],              true),
    "gss-lazy-nosupp"     => SolverConfig("gss", gssbin("1ff87ba"), [_gss_base; "--no-supplementals"],      true),
    "gss-lazy-norestarts" => SolverConfig("gss", gssbin("1ff87ba"), [_gss_base; "--restarts"; "none"],      true),
    "gss-lazy-cliques"    => SolverConfig("gss", gssbin("1ff87ba"), [_gss_base; "--cliques"],               true),
    # ── HISTORICAL. Pre-NDS-fix builds and the A/B arm that isolated the fix. Kept so the
    #    logs already on disk stay attributable to a named configuration; a run of one is
    #    a deliberate act, never a paper column. See the header above.
    "gss-proof"      => SolverConfig("gss", gssbin("2180663"), _gss_base,                                   true),
    "gss-lazy-base"  => SolverConfig("gss", gssbin("39ca857"), _gss_base,                                   true),
    "gss-nostaged"   => SolverConfig("gss", gssbin("39ca857"), ["--no-clique-detection"],                   true),
    "gss-nosupp"     => SolverConfig("gss", gssbin("39ca857"), [_gss_base; "--no-supplementals"],           true),
    "gss-norestarts" => SolverConfig("gss", gssbin("39ca857"), [_gss_base; "--restarts"; "none"],           true),
    "gss-cliques"    => SolverConfig("gss", gssbin("39ca857"), [_gss_base; "--cliques"],                    true),
    "gss-proof-nds"      => SolverConfig("gss", gssbin("861a84f"), _gss_base,                               true),
    "gss-lazy-base-nds"  => SolverConfig("gss", gssbin("84f1d3e"), _gss_base,                               true),
    "gss-nostaged-nds"   => SolverConfig("gss", gssbin("84f1d3e"), ["--no-clique-detection"],               true),
    "gss-nosupp-nds"     => SolverConfig("gss", gssbin("84f1d3e"), [_gss_base; "--no-supplementals"],       true),
    "gss-norestarts-nds" => SolverConfig("gss", gssbin("84f1d3e"), [_gss_base; "--restarts"; "none"],       true),
    "gss-cliques-nds"    => SolverConfig("gss", gssbin("84f1d3e"), [_gss_base; "--cliques"],                true),
    # ── tab:configs-lad (M7.5; bio is hard-excluded for every lad-* key) ──
    "lad"            => SolverConfig("lad", ladsolverpath, ["-f", "2", "-c", "4"],                          false),
    "lad-clique"     => SolverConfig("lad", ladsolverpath, ["-f", "0", "-c", "2"],                          false),
    "lad-noclique"   => SolverConfig("lad", ladsolverpath, ["-f", "0", "-c", "0"],                          false),
    # `proves` alone selects proof logging: runladsolver supplies -P/-O with the file
    # names, so the bare -P must NOT appear here (it takes a FILE argument).
    "lad-alldiff-pl" => SolverConfig("lad", ladsolverpath, ["-f", "0", "-c", "0"],                          true),
    "lad-fc-pl"      => SolverConfig("lad", ladsolverpath, ["-f", "1", "-c", "0"],                          true),
    # ── LAD construct-label column (docs/runs/lad-labels-2026-10-28.md) ──
    # Same solve as lad-alldiff-pl; a separate key so its run blocks never become the last
    # block of the published lad-alldiff-pl logs. Needs the labelling LAD binary (ladveri
    # 0e8ef31+, sha256 1c608339…) installed as $LAD_SOLVER; the labels are inert for VeriPB
    # and the proof is byte-identical modulo them, so the solve measures nothing new.
    "lad-alldiff-lbl" => SolverConfig("lad", ladsolverpath, ["-f", "0", "-c", "0"],                         true),
    # ── LAD at proof-logging parity with Glasgow (ladveri branch proof-parity, 2026-11-24):
    # levels and deletions, restarts logged, clique detection off (-n) instead of no proof.
    # Needs that binary as $LAD_SOLVER; older ones reject -n. bio is refused by -P.
    "lad-parity"     => SolverConfig("lad", ladsolverpath, ["-f", "0", "-c", "0", "-n"],                    true),
    "lad-parity-fc"  => SolverConfig("lad", ladsolverpath, ["-f", "1", "-c", "0", "-n"],                    true),
    # The general trimmer's column on lad-parity's proofs, as gss-lazy-am-ft is on
    # gss-lazy-am's: same binary ($LAD_SOLVER = the dc864cf build) and switches.
    "lad-parity-ft"  => SolverConfig("lad", ladsolverpath, ["-f", "0", "-c", "0", "-n"],                    true),
    "lad-parity-cake-ft"  => SolverConfig("lad", ladsolverpath, ["-f", "0", "-c", "0", "-n"],                    true),
)

const default_config = "gss-lazy"   # current hardcoded behaviour: --staged --no-clique-detection --prove

    # The active entry. Flags additionally carry the legacy `no-supplementals` arg.
solverconfig() = SOLVER_CONFIGS[_cfg[].config]

    # The append-only per-instance log. It lives OUTSIDE the proof tree: the proof
    # directory is deleted at last use, and the record must survive that. One file per
    # (instance, solver, configuration) so configurations never overwrite each other.
logpath(ins) = logroot * ins * "." * solverconfig().kind * "." * _cfg[].config * ".out"
logopen(f, ins) = open(f, logpath(ins), "a")

    # The solver's own stdout. Stays in the proof directory and is truncated per solve:
    # the SAT/UNSAT verdict is grepped out of it, so it must never carry a previous run's.
solveroutpath(ins) = _cfg[].proofs * ins * ".solverout"

    # Opens a run in the append-only log. Every re-run of any configuration appends its own
    # block, so a partial cluster run stays readable and no configuration destroys another's
    # record. Readers take the LAST block.
function runheader(ins)
    logopen(ins) do f
        println(f, "=== RUN ", Base.Libc.strftime("%Y-%m-%dT%H:%M:%S", time()),
                   " ", gethostname(), " ", _cfg[].config, " ===")
        # Provenance inside every block, so a log is attributable without the benchlog:
        # the limits actually in force, the binary and its switches, the resolv gate, and
        # the trimnalyser revision. `run KEY value`, one line each, like every other stage.
        let c = _cfg[]
            println(f, "run LIMITS stnopl=", c.nopltimeout, " st=", c.solvertimeout,
                       " tt=", c.trimtimeout, " vt=", c.veriftimeout, " ct=", c.caketimeout,
                       " maxmem=", c.maxinstmem_gb, " threads=", Threads.nthreads())
            println(f, "run SOLVER ", solverconfig().binary)
            println(f, "run FLAGS ", join(solverflags(), " "))
            println(f, "run RESOLV_GATE ", !c.resolv ? "off" : !c.verif ? "none" :
                                            (c.cake && c.cakegate) ? "veripb+cake" : "veripb")
            println(f, "run TRIMNALYSER ", _trimrev[])
            # Heap and stack cake will run with, and how they reach it — see cakeflags()
            # in output.jl for why "env" means "4 GB whatever the numbers say" on the
            # post-2026-08-27 binary.
            c.cake && println(f, "run CAKE_HEAP_MB ", cake_heap_mb(), " STACK_MB ", cake_stack_mb(),
                                 " VIA ", cake_takes_flags(cakepbpath) ? "flags" : "env")
        end
        # bio graphs are DIRECTED. LAD reads them as undirected without warning, so its
        # verdict answers a different question than Glasgow's (on bio 001->002 Glasgow
        # says SAT and LAD says UNSAT), and CakePB rejects the encoding outright so the
        # row can never be verified either. Stamped inside the run block, not inferred
        # from the instance name, so a reader who has only the log still cannot average
        # these into a solver comparison by accident. † in tab:configs-lad.
        solverconfig().kind == "lad" && startswith(ins, "bio") &&
            println(f, "lad VALIDITY DIRECTED_UNSOUND")
    end
end

    # One greppable KEY SUBKEY VALUE line, so a table cell can be filled from the log alone.
logstage(ins, key, val) = logopen(ins) do f; println(f, key, " ", val) end
solverflags()  = _cfg[].nosup && "--no-supplementals" ∉ solverconfig().flags ?
                     [solverconfig().flags; "--no-supplementals"] : solverconfig().flags

# ══ Config ══════════════════════════════════════════════════════════════════════════════
mutable struct Config
    inst           ::Union{String,Nothing}
    clit           ::Bool
    atable         ::Bool
    clean          ::Bool
    rand           ::Bool
    sort_by_size   ::Bool
    verif          ::Bool
    cake           ::Bool
    cakegate       ::Bool     # resolv recurses only past a Cake-verified trimmed proof; `nocakegate` lifts it
    profile        ::Bool
    nonorm         ::Bool
    core           ::Bool
    solve          ::Bool
    resolv         ::Bool
    allgraphs      ::Bool
    instfile       ::Union{String,Nothing}
    pack           ::Bool
    render         ::Bool
    overwrite      ::Bool
    nosup          ::Bool
    keepraw        ::Bool
    companion      ::String
    subprocess     ::Bool
    minnodes       ::Int
    maxnodes       ::Int
    solvertimeout  ::Int
    nopltimeout    ::Int
    trimtimeout    ::Int
    veriftimeout   ::Int
    caketimeout    ::Int
    minfreemem     ::Int
    mindiskfree    ::Int
    maxinstmem_gb  ::Float64
    proofs         ::String
    config         ::String
end

const _cfg = Ref{Config}()

    # The trimnalyser revision that is running, stamped into every run block. Filled once
    # by parse_config!; the trim subprocess (25k of them per run) does not ask git.
const _trimrev = Ref("unknown")

const argflags = Set(["clit","core","verif","cake","no","rand","sort","clean","atable",
                      "profile","solve","resolv","allgraphs","keepraw","subprocess"])

function parse_config!(args=ARGS)
    argval(prefix, T, default) = (i = findfirst(x -> startswith(x, prefix), args);
                                   i !== nothing ? parse(T, args[i][length(prefix)+1:end]) : default)
    config_val = let i = findfirst(x -> startswith(x, "config="), args)
        i === nothing ? default_config : String(args[i][8:end])
    end
    haskey(SOLVER_CONFIGS, config_val) ||
        error("unknown config=$config_val — valid keys: " * join(sort(collect(keys(SOLVER_CONFIGS))), ", "))
    # Namespaced per configuration: two configurations of one instance must not collide
    # on <ins>.opb in a single flat directory.
    proofroot     = _cluster ? "/scratch/arthur/proofs/" : abspath_base*"proofs/"
    defaultproofs = proofroot * SOLVER_CONFIGS[config_val].kind * "/" * config_val * "/"
    proofs_dir = begin
        i = findfirst(x -> isdir(x), args)
        # every path is built as proofs*ins*ext, so a dir given without its trailing
        # slash silently writes <dir><ins>.opb *beside* the directory instead of in it.
        i !== nothing ? (endswith(args[i], "/") ? args[i] : args[i] * "/") : defaultproofs
    end
    inst_val = begin
        i = findfirst(x -> isfile(proofs_dir*x*pbp) && isfile(proofs_dir*x*opb), args)
        i === nothing && (i = findfirst(x -> !isdir(x) && is_instance_name(x), args))
        i !== nothing ? args[i] : nothing
    end
    tt = argval("tt=", Int, 45)
    instfile_val = let i = findfirst(x -> startswith(x, "instfile="), args)
        i !== nothing ? String(args[i][10:end]) : nothing
    end
    # companion=<tag> selects ONE companion trimmer and turns the run into that trimmer's
    # column: solve, trim with it, verify its output. Our own trimmer and the untrimmed
    # proof's elaboration are deliberately not re-measured -- both are already published,
    # from runs with these same parameters, and re-deriving them would cost days of solver
    # time to reproduce numbers we have.
    companion_val = let i = findfirst(x -> startswith(x, "companion="), args)
        i === nothing ? "" : String(args[i][11:end])
    end
    if !isempty(companion_val)
        companion_val in ("ft", "tb") ||
            error("companion=$companion_val — valid values: ft, tb")
        # The two must agree or the run writes one trimmer's numbers into the other's log.
        endswith(config_val, "-" * companion_val) || error(
            "companion=$companion_val with config=$config_val: the config key must end " *
            "in -$companion_val, or the two runs collide in /cluster/arthur/logs")
    end
    _cfg[] = Config(
        inst_val,
        "clit"             in args,
        "atable"           in args,
        "clean"            in args,
        "rand"             in args,
        "sort"             in args,
        "verif"            in args,
        "cake"             in args,
        !("nocakegate"     in args),
        "profile"          in args,
        "no"               in args,
        "core"             in args,
        "solve"            in args,
        "resolv"           in args,
        "allgraphs"        in args,
        instfile_val,
        "pack"             in args,
        "render"           in args,
        "overwrite"        in args,
        "no-supplementals" in args,
        "keepraw"          in args,
        companion_val,
        "subprocess"       in args,
        argval("minnodes=", Int,     0),
        argval("maxnodes=", Int,     typemax(Int)),
        argval("st=",       Int,     5),
        argval("stnopl=",   Int,     60),
        tt,
        argval("vt=",       Int,     tt),
        argval("ct=",       Int,     argval("vt=", Int, tt)),
        argval("minmem=",   Int,     _cluster ? 100 : 4) * 1024^3,
        # Disk admission gate. Sibling of minmem=, and for the same reason: nothing else
        # protects the node's DISK. LAD proofs carry no deletions and grow with search
        # length, so a full-benchmark LAD run writes proofs that are orders of magnitude
        # larger than Glasgow's, and ninety threads each holding one can fill /scratch
        # between two polls of anything coarser. 0 disables.
        argval("mindisk=",  Int,     _cluster ? 300 : 0) * 1024^3,
        argval("maxmem=",   Float64, _cluster ? 50.0 : 8.0),
        proofs_dir,
        config_val,
    )
    mkpath(_cfg[].proofs)
    mkpath(logroot)
    if !_cfg[].subprocess
        _trimrev[] = try
            repo = dirname(@__DIR__)
            rev = readchomp(pipeline(`git -C $repo rev-parse --short HEAD`, stderr=devnull))
            dirty = !isempty(readchomp(pipeline(`git -C $repo status --porcelain -- src scripts bin`, stderr=devnull)))
            dirty ? rev * "-dirty" : rev
        catch
            "unknown"
        end
    end
    return _cfg[]
end
