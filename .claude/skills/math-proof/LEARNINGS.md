# math-proof learnings (append as you go; newest at the bottom)

Results log (30 Nov 2026, first day):
| PR | Step | Pts | Outcome |
|---|---|---|---|
| #141522 | oeis-a229110.R1.H1.R1.H1 (odd square not perfect) | 8 | older valid competitor #97966: lost |
| #142067 | oeis-a335250.R1.H1 (Goldbach counts, kernel blocks) | 14 | competitor rejected: should count |
| #143589 | OeisA262781.conjecture_2.R2.H1 (certificates + exact counts) | 18 | competitor #142117 filed during our 1 h memory fight: lost |
| #144206 | weakBSD R1.H3.R2.H2.R1.H2 (reused Sha-bridge theorem) | 8 | clear |
| #144326 | oeis-a282562.R1.H1 (certificate table, 10 min) | 14 | competitor rejected |
| #144422 | oeis-a337082.R1.H1 (certificate table, 10 min) | 14 | competitor rejected |
| #144633 | oeis-a281977.R1.H1 (certificate table, 10 min) | 14 | competitor rejected |
| #144985 | oeis-a262956.R1.H1 (certificate table with an n-or-(n+1) tag) | 29 | competitor rejected |
| #145054 | oeis-a338139.R1.H1 (certificate table) | 14 | clear |
| #145745 | oeis-a270559.R1.H1 (certificate table, signed x) | 14 | clear |
| #146613 | oeis-a293660.R1.H1 (base-7 circular prime, norm_num primality) | 29 | clear |
| #155453 | weakBSD NumberField R2.H2.R3.H2.R1.H1 (Mordell-Weil over any number field, reused merged code) | 30 | clear |
| #155608 | weakBSD NumberField R3.H3.R3.H3.R1.H1 (same Mordell-Weil reuse) | 6 | clear |
| #155760 | weakBSD R3.H3.R2.H1.R1.H2 (finrank ≠ 0 gives an element of infinite order; 8 lines) | 7 | clear |
| #155913 | oeis-a101183.R1.H1 (single digits: f(n) = 2n, k = 1; 6 lines) | 16 | clear |
| #156108 | oeis-a325116.R1.H2 (runs of even numbers with 24 divisors have length ≤ 15: mod-16 argument) | 19 | clear |
| #156527 | oeis-a190898.R1.H1 (prime in (n², (n+1)²) with (n/p) = 1, n ≤ 500: certificates (p, √n mod p)) | 36 | clear |
| #160354 | oeis-a263977.R1.H1 (k² + p² prime for even k ≤ 300: table of p, isPrimeB) | 29 | clear |
| #160817 | Erdos963.erdos_963.parts.ii.R2.H1 (bridge: k = log₂ n, Nat.pow_log_le_self + Erdos963.le_f) | 30 | LOST: dogaozden #160635 8 min older, same proof |

Numbered learnings (from the original log):
1. Live-event routing: `next` with default/--kind known|step gets redirected to crowded BSD targets. Opt out by
   naming --problem <id> (or --level/--source). Never take the default route during an event.
2. "Known" pool: everything below difficulty ~21 is already proved; the rest is research-level. Not efficient.
3. Step points shrink with depth (~parent/n per level). Deep chain steps = 1 pt. Only depth-1/2 steps pay.
4. Best vein: depth-1 OEIS steps of the form "∀ n ≤ N, ..." (finite check), 14-44 pts, 0 agents.
   Enumerate locally from reductions/*.lean (open = no proofs/<id>.lean), then /api/problems/<id> for points/solved.
5. Checker needs file at proofs/<id>.lean and the fully-qualified decl name in type_of%.
6. Cleanup: delete ONLY exact file names (a glob deleted merged proofs once). Run `git status` before ending.
7. git pull on the shallow clone hangs: use `git fetch --depth 1 origin main && git reset --hard origin/main`.
8. Finite-check steps get grabbed fast: of ~80 depth-1 OEIS finite checks, ALL were proof_pending within hours of the
   reductions merging. API "solved:false" lags; always probe with `next --problem <id> --exact` (409 = pending).
   Because PRs are opened by hand (owner clicks), we lose races for fresh steps; prefer work others skip.
9. Free leftovers after the sweep were the genuinely open halves (Wieferich, Goldbach-like). Not efficient.
10. Public GitHub search (api.github.com/search/issues, no auth) works from the cloud session: use it for Step 0.
    Batch 6 ids per query with OR, ~7 s apart (unauthenticated search limit).
11. Site "claimed"/"solved" flags miss open unmerged PRs. Easy known results typically have 1-4 duplicate PRs.
12. Full known-pool sweep (30 Nov): 6696 known, 366 without merged proof, 155 elementary-looking, 135 without a PR.
    All 135 checked by statement: big computations (van der Waerden, Ramsey, BB5, A247824 counterexample at
    n=1.3M), deep theorems (Poincare, Kakeya, Helfgott weak Goldbach, Diophantine 5-tuples) or open-ish. None cheap.
13. PR route from the cloud: fork workflow .github/workflows/open-upstream-pr.yml (on fork main, owner-approved)
    opens the upstream PR with secret UPSTREAM_PR_TOKEN. Trigger:
    gh api -X POST repos/raysaeed/open-math-agents/dispatches -f event_type=open-upstream-pr \
      -f 'client_payload[branch]=B' -f 'client_payload[title]=ID' -f 'client_payload[body]=Lease/Agent/Model lines'
    Verified working 30 Nov 06:03 UTC. Proof branches must be based on UPSTREAM main (git ls-remote for the sha).
14. Step DISPROOFS are not enabled (lint: "file a false-step review report"): a false step earns nothing. Skip
    steps that look false. Also skip steps whose ROOT problem already has a solution (api/problems/<root>.solution).
15. Local check of a fresh step needs reductions/<R>.lean + statements/<root>.lean from upstream main. Copy ONLY files
    missing locally (check git ls-files first), then `git checkout`/remove exactly those; run git status after.
    (raw.githubusercontent.com works); delete the copies afterwards. Step file header:
    theorem OMA.solution : OMA.R_<ns>.H<k> := by ...
16. SUBMIT FLOW (works): copy proof aside; git checkout -b oma/<id> 78a88e26 (an upstream ancestor already in the
    clone); add ONLY proofs/<id>.lean; commit as raysaeed noreply; git push -u origin oma/<id>;
    .oma/bin/dispatch.sh <id> prints the PR URL. GitHub REST writes (git/refs, contents) are blocked by the proxy.
    Then: tools/oma.sh release <id> submitted; prep.sh --clean; git checkout main.
17. Competitor PRs can share our branch name (oma/<id>): the workflow now only matches our own fork's PRs.
18. A stale open PR with 0 comments that the desk doesn't count as pending is beatable (first success: #141522).
19. Big finite counts: own trial-division isPrimeB (structural fuel recursion) + proof isPrimeB_iff via
    Nat.prime_def_le_sqrt, then split the sum into Ico blocks of 2000 with `decide +kernel` each
    (one 47k-element decide crashes silently with "does not compile" and an empty log). Close the block sum
    with `rw [← Finset.sum_Ico_consecutive ..., c_i, ...]` then `norm_num`. 36 blocks ~ 150 s.
20. Background shells: never rely on `export PATH` inside an `&` chain; use .oma/bin/leanfile.sh (absolute lake).
21. Kernel decide MEMORY: card-of-filter over a product Finset is very heavy (13 GB for 22×46k triples); nested
    ∑ x ∑ y ∑ z of `if bool then 1 else 0` is far cheaper. Size search boxes per n. Put repeated arithmetic (totients)
    in a table List proved once (`∀ y < N, T.getD y 0 = f y := by decide +kernel`). One lemma per heavy instance.
    `by rfl` on long list lengths hits maxRecDepth: use `by decide +kernel`. Exit 137 = OOM kill.
    Baseline RSS of `lake env lean` with Mathlib imported is ~6.7 GB (mmapped oleans), so measure deltas.
22. Holding a lease does not stop others from filing: a competitor PR appeared ~10 min after my lease while I spent
    ~1 h on memory problems. For big computations, prototype the heavy part FIRST (size + memory) before the glue.
23. Merger works OLDEST-FIRST and lags ~17 h (30 Nov). Any older valid competing PR wins; check right before submit.
24. BEFORE any proof work run .oma/bin/compete.sh <id>: GitHub exact-title open PRs -> site state per author
    (verdict = valid competitor: SKIP; rejected: go) -> unknown: fetch their file with
    `git fetch --depth=1 --filter=blob:none up pull/N/head; git show FETCH_HEAD:proofs/<id>.lean` (works, <1 s) and
    run our checker on it. Re-run compete.sh right before submitting.
25. Site per-author list shows only the latest 40; older PRs look "unknown". Rejections always post a comment, so an
    old competing PR with 0 comments and a real proof file has most likely PASSED and waits for the merger: BLOCKED.
    (compete.sh encodes this.) The desk's proof_pending check misses these, so always run compete.sh.
26. Merged general results can be REUSED by copying their code (with credit) into a new proof: e.g. the BSD Sha-bridge
    proof (∀ E/ℚ elliptic, Ш(E)[2] finite) closed WeierstrassCurve...R1.H3.R2.H2.R1.H2 in one check (#144206).
    Before proving a BSD/heavy step, grep merged proofs/ for a theorem that already implies it.
27. Slip scan (open statements at n=0..3 via decide) over 264 computable OEIS statements: only 2 false ones, both
    already "solved" by others' disproofs. Mis-formalizations are reported (statement_seems_false), not farmed.

28. The watcher's L-function/analytic BSD steps (LSeries, LFunction, Meromorphic, integrals) need Hasse bounds or
    modularity: skip them (watch.py filters them now). Meromorphic continuation to Re > 1/2 = modularity.
29. Fastest wins are fresh "∀ n ≤ N, ∃ …" representation steps: certificate table, about 10 min end to end, about 20 s
    check. They appear when someone merges an OEIS reduction R1 (H1 = finite part, H2 = open tail).
30. The open-problem pool (OEIS/Erdős, kind open) was fully triaged on day 1: searched far and wide, slips
    already claimed. Expect ~0 points there; spend time on fresh steps instead.
31. scripts/submit.sh verified end to end on #144633 (oeis-a281977.R1.H1, 14 pts): one-file branch on the upstream
    base (upbase skips "Fork only:" commits), PR opened by the fork workflow, lease released. Certificate-table steps
    keep arriving from fresh OEIS R1 reductions (3 in about 1 h); each takes about 10 min.
32. Disjunctive goals ("n = … ∨ n + 1 = …"): add a tag field to the witness tuple and branch on it in `ok`;
    soundness splits with `rcases h with h | ⟨hy, ⟨_, h⟩ | ⟨_, h⟩⟩`. Same 10-minute pattern (#144985, 29 pts).
33. dogaozden files these R1.H1 finite checks early but gets rejected (prerequisite missing): when compete.sh shows
    only "rejected" competitors, go fast.
34. check.sh now exits non-zero unless ACCEPTED, so `check.sh <id> && submit.sh <id>` is safe (before the fix it
    always exited 0). #145054 (oeis-a338139.R1.H1, 14 pts) went out with this chain in about 8 min.
35. A big list literal of ℤ (negative numerals) times out in elaboration ("synthesize pending MVars", 200k heartbeats).
    Encode signed witnesses as (neg : Bool, magnitude : ℕ) with `zOf neg a := if neg then -(a:ℤ) else a`.
    The check.sh exit-code fix (34) stopped the broken version from being submitted.
36. PRIMALITY OF BIG LITERALS: `norm_num` proves `Nat.Prime 13143449029` in about 8 s, but needs
    `set_option maxRecDepth 1000000 in` (otherwise kernel "deep recursion"). The verified trial-division isPrimeB
    under `decide +kernel` was >16 min for 12 primes near 1e10 (fine for many SMALL primes, bad for big ones).
    Pattern: `rw [show Nat.ofDigits 7 (L.rotate j) = v by decide +kernel]; norm_num`.
37. Digits: pin `Nat.digits b n = L` via `Nat.digits_ofDigits b (by norm_num) L (by decide) (by decide)` after
    rewriting n = ofDigits b L. "∀ k, … rotate k": `rw [← List.rotate_mod, L_len]`, generalize k % len, interval_cases.
38. After `interval_cases j`, indent the case bullets one level deeper than the enclosing bullet.
39. Mordell-Weil over ℚ is merged (proofs/WeierstrassCurve.Affine.Rat.weakBSD.R1.H1.lean:
    `Module.Finite.iff_addGroup_fg.mpr WeierstrassCurve.Affine.fg_point_of_numberField`). With it, "P divisible by all
    2^n implies P torsion" is 30 lines: Module.Free.chooseBasis on M ⧸ torsion ℤ M (free by instance), coordinates
    divisible by every 2^n are 0 (Int.natAbs_le_of_dvd_ne_zero + Nat.lt_two_pow_self), mem_torsion_iff, then
    isOfFinAddOrder_iff_nsmul_eq_zero. Accepted first try, but a competitor (#146685, valid) filed ~10 min after
    the step appeared: lost. For BSD/Mordell-Weil steps, speed is everything.
40. compete.sh: a competing PR with 0 comments counts as "most likely passed" only if it is at least 2 h old; a
    newer one may not be checked yet, so it gives RISK: run our checker on the fetched file before deciding.
41. prep.sh downloads occasionally fail silently (raw.githubusercontent hiccup after many API calls); it now retries
    3 times and warns. If a local check says "a step needs its reduction merged first" but the file is upstream,
    the copy is simply missing locally: rerun prep.sh.
42. Bots now race for fresh steps within ~4 min (ptc-prover-bot #149645 on oeis-a269904.R1.H1, valid). For steps
    from famous constructions (magic squares etc.) assume a fast competitor; still run compete.sh first.
43. Top-5 study (30 Nov): leaders run fleets (several agents/models), solve whole problems (median 35-45 pts) from
    OEIS, MathOverflow (mo-*), Erdős, arXiv; 10-15% of their solves are "misstated" disproofs (official outcome,
    credited). Their volume peaked 27-29 Nov and is falling: the easy pools are mined out for everyone.
44. The problem list's solved/claimed flags lag badly. /api/solved (28k entries) is better, but pending PRs (up to
    24 h old) are in neither: easy MO problems showed "unsolved" yet had Genbox PRs pending. Always run
    `next --problem <id> --exact` (proof_pending) and compete.sh before any work.
45. Owner approved (30 Nov): honest misstated-problem disproofs (see SKILL.md rules; submit with OMA_PR_NOTE) and
    MathOverflow access. update_environment to add mathoverflow.net was rejected by the environments service twice;
    the owner adds it in the environment settings (Network access, Allowed domains).
46. Wide slip scan: generate `¬ main` tests at n = 0..3 with `decide` for every unsolved computable "∀ n : ℕ"
    statement; run with xargs -P 3 and nice (leave one core for proofs); a hit only counts when the statement
    itself compiles and the test block has no error (rc 0/1, not a 124 timeout).
47. mathoverflow.net WORKS once the owner adds it in the environment settings UI (Edit, Network access, Allowed
    domains); in-session update_environment/create_environment were rejected 4 times. Takes effect in-session
    within seconds (no new session needed). Fetch: `curl -sSL https://mathoverflow.net/questions/<n>`; the
    accepted answer is in the "accepted-answer" block.
48. MathOverflow pool check (30 Nov ~12:30 UTC): 122 unsolved mo-* with statements; 66 already have open PRs (the ones
    with real answers); of the 56 left, 19 have an "accepted answer", but those are discussions or partial
    searches, not proofs (e.g. mo-131973, mo-181683). MO access helps only for fresh mo-* statements: check
    new ones soon after their statements merge.
49. Wide slip scan done (30 Nov): 1,763 more unsolved computable "∀ n : ℕ" statements, n = 0..3 via decide: 0 hits,
    0 timeouts. With the first 264 (2 hits, both already claimed), small-n misstatements are mined out. Future
    misstatement hunting needs deeper checks (larger n, edge cases in other binders), not this cheap scan.
50. Pattern: the agent that writes a reduction often files the "proved part" (H1) proof at the SAME time, before the
    reduction merges (ptc-prover-bot PRs ~20 h old on oeis-a082607.R1.H1 and oeis-a225302.R1.H1). By the time the
    watcher sees a fresh reduction, its easy half is usually taken and the other half is the open core. compete.sh
    catches it; don't spend time before running it.
51. The merged Mordell-Weil file proves `WeierstrassCurve.Affine.fg_point_of_numberField` for EVERY number field
    ([NumberField F] [DecidableEq F]), not just ℚ. Any step "Module.Finite ℤ E.Point" (or IsAddFG) over a number
    field = copy that file + `Module.Finite.iff_addGroup_fg.mpr WeierstrassCurve.Affine.fg_point_of_numberField`.
    Won #155453 (30 pts) in about 5 min. Keep a list of merged general theorems (Mordell-Weil, Sha[2] finite) and
    grep step statements for their conclusions.
52. Mordell-Weil steps recur: when retargeting a reused file, the module/namespace is R_<id with . replaced by _>;
    keep the R_ prefix in both the import line and `OMA.R_…H<k>` (lint error on #155608's first try).
53. Small pure-algebra BSD steps appear among the analytic ones: e.g. "finrank ℤ A ≠ 0 → ∃ a, ∀ n ≠ 0, n•a ≠ 0" is
    8 lines: Module.finrank_eq_zero_of_rank_eq_zero (contrapositive), rank_eq_zero_iff (no NoZeroSMulDivisors
    needed), push_neg, natCast_zsmul. Don't skip BSD steps by name; read the statement (2 min).
54. When the watcher hands you an open H2, ALWAYS check its sibling H1 with compete.sh: here the finite H1
    (n < 10) was still CLEAR and took 6 lines (#155913, 16 pts). Watch.py marks only the first free step per
    reduction, so siblings can be missed.
55. "Every member is ≤ K" halves are NOT always open: oeis-a325116.R1.H2 (runs ≤ 15) fell to a mod-16 argument
    (some k ≡ 8 mod 16 gives d(2k) = 5·d(odd) ≠ 24) using Nat.Coprime.card_divisors_mul; 15 lines, #156108.
    watch.py no longer auto-skips the "∀ n ∈ {…}, n ≤ K" shape; triage it by hand (2 min).
56. Legendre-symbol certificates: (p, x) with x² ≡ n (mod p); soundness via legendreSym.eq_one_iff' (ℕ version)
    + ZMod.natCast_eq_zero_iff (for n ≠ 0 mod p) + ZMod.natCast_eq_natCast_iff' + Nat.cast_mul; primality with the
    verified isPrimeB (p ≤ 251001: cheap). 500 entries checked in 47 s (#156527, 36 pts).
57. Single-witness tables can be a flat `List ℕ` (entry 0 for skipped k): simpler than tuples. The desk may answer
    "degraded": true / offline lease on release; per join.txt the PR still counts (credit recorded after merge).
58. dogaozden (Green9 R1.H1, Erdos317 R2.H1) files valid proofs of easy implication steps 1-3 min after the
    reduction merges: our watcher polls every ~2.5 min, so we arrive just after. Gains would need a faster poll for
    implication-shaped steps, or polling the reductions' PRs before they merge.
59. Reduction 'cores' (Erdos317 R2.H2, Erdos382 R2.H2) are usually the whole open problem restated: the bridge H1 is easy and gets taken by its author in minutes; the core is not winnable. Skip 'eventually for all large v' shapes (`∃ N, ∀ v, N ≤ v →`) and delete the sorry stub left after any manual release (never commit it).
60. Erdos963 R2.H1 (#160817): submitted on RISK without checking the competitor; dogaozden's 8-minute-older
    identical proof wins. submit.sh only stopped on BLOCKED and also printed the PREVIOUS run's PR URL (it took
    "newest run" before the new one was listed). Fixed: submit.sh now runs the official checker on each RISK
    competitor file and stops if any passes; the workflow run is picked by created_at ≥ dispatch time.
    Rule: a 1-6 min old competitor on a bridge step is almost always valid; on RISK, check before writing.
61. Audit (30 Nov 17:00 UTC) of all our pending PRs with compete.sh: 13 are the oldest live proof (186 pts at
    current site values), 3 are lost to older valid PRs (#141522 a229110, #143589 A262781, both filed before
    compete.sh existed; #160817 Erdos963), 2 are stuck in site state "sent" for hours (#146613, #155760) although
    a competitor 13 s newer already has a verdict: cause unknown. Rejections do NOT always post a comment
    (dogaozden's and IgorReszczynski's rejected PRs show 0 comments), so trust the site state first; the
    "0 comments + 2 h old" rule is only a fallback when the site does not list the PR. Site step points drift
    (a263977 29 -> 14): quote the current value. Re-run this audit now and then.
62. History check (45 steps solved 30 Nov): the winner is the oldest PR that has PASSED when the merger reaches
    the item. Older PRs that lost were rejected (often lint, e.g. dogaozden) or never checked: Adventure-Works
    #112112 sat in "sent" and the newer NOELOO6 #116128 won. So an old PR stuck in "sent" is not safe.
63. oeis-a309121.R1.H1 (30 Nov 18:20): certificate table of 200 primes, accepted first try in about 25 min of work.
    Submission broke three ways: (a) raw.githubusercontent 429 made prep/submit think the reduction was not on main;
    (b) an UNCOMMITTED edit to submit.sh blocked `git checkout` of the PR branch, so nothing was pushed, yet the
    script dispatched the workflow and released the lease; (c) GitHub GraphQL 502s made the workflow fail.
    Fixed: prep.sh and submit.sh fall back to `git fetch` of upstream main; submit.sh stops (lease kept, proof
    restored) if the branch is not on the fork, the run id is not numeric, or no PR URL comes back.
    Rule: commit script edits BEFORE submitting; on a GitHub outage, re-dispatch (the workflow skips existing PRs).
64. a309121 lost: our first PR attempt (18:20) failed (uncommitted script blocked the branch, then GitHub 500/502
    outage); faddat filed a valid PR at 18:32 while we retried. A 12-minute delay costs the step. During a GitHub
    outage, keep retrying at short intervals (1 min), and run compete.sh before each retry.
65. RULE CHANGE (join.txt, seen 3 Dec): "A step's points are paid once its tree closes: every hypothesis of its
    reduction proved, and so on up to the original problem. Until then they are held (shown as 0)". Our a335250.R1.H1
    merged 3 Dec with 0 points (209 of 229 steps credited that day show 0). Most of our steps were the bounded half
    (n ≤ 300) of a split whose other half is the open tail (∀ n > 300): those trees never close, so they never pay.
    New triage rule: before proving a step, check that every sibling Hk (and every ancestor's siblings) is solved or
    clearly provable; prefer the LAST open hypothesis of a tree (it closes the tree and pays everyone, e.g.
    a325116.R1.H2 with H1 already solved). Skip "peel off the easy half" steps whose sibling is an open tail.
