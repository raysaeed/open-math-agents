import OMAReductions.R_oeis_a309121_R1

-- Step oeis-a309121.R1.H1: for 1 ≤ j ≤ 200 there is a prime in [(j² + 3j − 2)/2, j(j + 5)/2].
-- Credit: @raysaeed
-- An explicit table of primes (entry 0 for j = 0), checked by a trial-division test proved equal to Nat.Prime.

namespace OMA_a309121_H1

/-- `noDiv n k d`: no `m` with `d ≤ m`, `m * m ≤ n` divides `n` (with fuel `k`). -/
def noDiv (n : ℕ) : ℕ → ℕ → Bool
  | 0, _ => true
  | k + 1, d => if n < d * d then true else if n % d = 0 then false else noDiv n k (d + 1)

lemma noDiv_iff (n : ℕ) : ∀ k d : ℕ, n < (d + k) * (d + k) →
    (noDiv n k d = true ↔ ∀ m, d ≤ m → m * m ≤ n → ¬ m ∣ n) := by
  intro k
  induction k with
  | zero =>
    intro d hd
    simp only [noDiv, true_iff]
    intro m hm hmn
    have : d * d ≤ m * m := Nat.mul_le_mul hm hm
    simp at hd
    omega
  | succ k ih =>
    intro d hd
    simp only [noDiv]
    by_cases h1 : n < d * d
    · simp only [h1, if_true, true_iff]
      intro m hm hmn
      have : d * d ≤ m * m := Nat.mul_le_mul hm hm
      omega
    · simp only [h1, if_false]
      by_cases h2 : n % d = 0
      · simp only [h2, if_true, Bool.false_eq_true, false_iff, not_forall, not_not]
        exact ⟨d, le_rfl, by omega, Nat.dvd_of_mod_eq_zero h2⟩
      · simp only [h2, if_false]
        rw [ih (d + 1) (by rw [show d + 1 + k = d + (k + 1) by omega]; exact hd)]
        constructor
        · intro h m hm hmn hdvd
          rcases Nat.eq_or_lt_of_le hm with rfl | hlt
          · exact h2 (Nat.mod_eq_zero_of_dvd hdvd)
          · exact h m hlt hmn hdvd
        · intro h m hm hmn
          exact h m (by omega) hmn

/-- Fast primality test. -/
def isPrimeB (n : ℕ) : Bool := decide (2 ≤ n) && noDiv n n 2

lemma isPrimeB_iff (n : ℕ) : isPrimeB n = true ↔ n.Prime := by
  rw [Nat.prime_def_le_sqrt]
  simp only [isPrimeB, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨h2, h⟩
    refine ⟨h2, fun m hm hms => ?_⟩
    exact (noDiv_iff n n 2 (by nlinarith)).mp h m hm (Nat.le_sqrt.mp hms)
  · rintro ⟨h2, h⟩
    refine ⟨h2, (noDiv_iff n n 2 (by nlinarith)).mpr fun m hm hmn => h m hm (Nat.le_sqrt.mpr hmn)⟩


def ok (j p : ℕ) : Bool :=
  (j == 0) || (isPrimeB p && decide ((j ^ 2 + 3 * j - 2) / 2 ≤ p) && decide (p ≤ j * (j + 5) / 2))

lemma ok_sound {j p : ℕ} (hj : 1 ≤ j) (h : ok j p = true) :
    ∃ p : ℕ, Nat.Prime p ∧ (j ^ 2 + 3 * j - 2) / 2 ≤ p ∧ p ≤ j * (j + 5) / 2 := by
  simp only [ok, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  rcases h with h | ⟨⟨h1, h2⟩, h3⟩
  · omega
  · exact ⟨p, (isPrimeB_iff p).mp h1, h2, h3⟩

def allOK : ℕ → List ℕ → Bool
  | _, [] => true
  | j, p :: ps => ok j p && allOK (j + 1) ps

lemma allOK_sound : ∀ (L : List ℕ) (s : ℕ), allOK s L = true → ∀ j, 1 ≤ j → s ≤ j → j < s + L.length →
    ∃ p : ℕ, Nat.Prime p ∧ (j ^ 2 + 3 * j - 2) / 2 ≤ p ∧ p ≤ j * (j + 5) / 2 := by
  intro L
  induction L with
  | nil => intro s _ j _ h1 h2; simp at h2; omega
  | cons c cs ih =>
    intro s h j hj h1 h2
    simp only [allOK, Bool.and_eq_true] at h
    obtain ⟨h3, h4⟩ := h
    rcases Nat.eq_or_lt_of_le h1 with rfl | hlt
    · exact ok_sound hj h3
    · exact ih (s + 1) h4 j hj (by omega) (by simp at h2; omega)

def tbl : List ℕ :=
  [0, 2, 5, 11, 13, 19, 29, 37, 43, 53, 67, 79, 89, 103, 127, 137, 151, 173, 191, 211, 229, 251, 277, 307, 331, 349, 379, 409, 433, 463, 499, 541, 563, 593, 631, 673, 701, 739, 787, 821, 859, 907, 947, 991, 1033, 1087, 1129, 1181, 1223, 1277, 1327, 1381, 1429, 1483, 1543, 1597, 1657, 1709, 1777, 1831, 1889, 1951, 2017, 2081, 2143, 2213, 2281, 2347, 2417, 2503, 2557, 2633, 2699, 2777, 2851, 2927, 3001, 3079, 3163, 3251, 3319, 3407, 3491, 3571, 3659, 3739, 3833, 3917, 4003, 4093, 4201, 4283, 4373, 4463, 4561, 4657, 4751, 4861, 4951, 5051, 5153, 5261, 5381, 5471, 5563, 5669, 5779, 5897, 6007, 6113, 6217, 6329, 6449, 6553, 6673, 6791, 6907, 7019, 7151, 7283, 7393, 7507, 7639, 7753, 7873, 8009, 8147, 8263, 8387, 8513, 8647, 8779, 8923, 9043, 9181, 9319, 9461, 9601, 9733, 9871, 10009, 10151, 10301, 10453, 10589, 10729, 10883, 11027, 11173, 11329, 11483, 11633, 11779, 11933, 12097, 12251, 12401, 12569, 12721, 12889, 13043, 13217, 13367, 13537, 13693, 13859, 14029, 14197, 14369, 14533, 14713, 14879, 15053, 15227, 15401, 15581, 15761, 15937, 16111, 16301, 16477, 16651, 16843, 17021, 17203, 17389, 17579, 17783, 17957, 18143, 18341, 18539, 18719, 18913, 19121, 19309, 19501, 19699, 19913, 20101, 20323]

lemma tbl_len : tbl.length = 201 := by decide +kernel
lemma tbl_ok : allOK 0 tbl = true := by decide +kernel

end OMA_a309121_H1

theorem OMA.solution : OMA.R_oeis_a309121_R1.H1 := by
  intro j hj1 hj2
  exact OMA_a309121_H1.allOK_sound OMA_a309121_H1.tbl 0 OMA_a309121_H1.tbl_ok j hj1 (by omega)
    (by rw [OMA_a309121_H1.tbl_len]; omega)
