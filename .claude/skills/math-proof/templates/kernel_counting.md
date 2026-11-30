# Template: exact counts / big finite computations in the kernel

Used for oeis-a335250.R1.H1 (#142067, 2·G(23498) = G(46996), about 70k primality tests) and OeisA262781 (#143589).

* Primality: never `decide` on `Nat.Prime` for big n. Use a trial-division Bool with structural fuel recursion and
  prove it equal to `Nat.Prime` once:
```lean
def noDiv (n : ℕ) : ℕ → ℕ → Bool
  | 0, _ => true
  | k + 1, d => if n < d * d then true else if n % d = 0 then false else noDiv n k (d + 1)
-- lemma noDiv_iff : n < (d+k)*(d+k) → (noDiv n k d = true ↔ ∀ m, d ≤ m → m*m ≤ n → ¬ m ∣ n)   (induction on k)
def isPrimeB (n : ℕ) : Bool := decide (2 ≤ n) && noDiv n n 2
-- lemma isPrimeB_iff : isPrimeB n = true ↔ n.Prime   (via Nat.prime_def_le_sqrt, Nat.le_sqrt)
```
  The full code is in the merged proof of oeis-a335250.R1.H1 (git show on the PR head, see compete.sh).
* Big sums: express the count as `∑ p ∈ Ico 0 (n+1), g n p` with a Bool-guarded `g`, split into `Ico` blocks of
  about 2000 and prove each block `by decide +kernel`, then close with
  `rw [← Finset.sum_Ico_consecutive _ (h₁) (h₂), c0, …]` and `norm_num`.
  One single 47k-element `decide` crashes silently ("does not compile" with an empty log).
* Memory: card-of-filter over a product Finset is very heavy (13 GB for 22×46k triples, OOM, exit 137); nested
  `∑ x ∑ y ∑ z, if bool then 1 else 0` is cheap. Size the search box per n. Put repeated arithmetic (totients) in a
  table `def T : List ℕ := […]` with `lemma : ∀ y < N, T.getD y 0 = f y := by decide +kernel`, proved once.
  One lemma per heavy instance (kernel caches are per declaration).
* Baseline RSS of `lake env lean` with Mathlib imported is about 6.7 GB (memory-mapped oleans): measure the delta.
* Prototype the heavy part FIRST (one block, time + memory) before writing the glue lemmas.
