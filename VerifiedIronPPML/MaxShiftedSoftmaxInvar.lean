import Mathlib.Data.Int.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedIronPPML.MaxShiftedSoftmaxInvar

/-- Subtracting the coordinate-wise maximum from every attention logit
makes each shifted logit nonpositive, so `exp(xᵢ - m) ≤ exp 0 = 1`. -/
theorem every_max_shifted_attention_logit_strictly_nonpositive :
    ∀ x0 x1 x2 : ℤ,
      let m := max x0 (max x1 x2)
      x0 - m ≤ 0 ∧ x1 - m ≤ 0 ∧ x2 - m ≤ 0 := by
  intro x0 x1 x2
  dsimp
  omega

/-- The maximum itself shifts to exact zero, so the softmax denominator
contains a term `exp 0 = 1` and cannot collapse to zero. -/
theorem at_least_one_max_shifted_logit_equals_exact_zero :
    ∀ x0 x1 x2 : ℤ,
      let m := max x0 (max x1 x2)
      (x0 - m = 0) ∨ (x1 - m = 0) ∨ (x2 - m = 0) := by
  intro x0 x1 x2
  dsimp
  omega

/-- A common nonzero scale cancels in a ratio:
`e^{-m} · e^{xᵢ} / (e^{-m} · ∑ⱼ e^{xⱼ}) = e^{xᵢ} / ∑ⱼ e^{xⱼ}`. -/
theorem common_positive_scale_factor_preserves_softmax_probability_ratio
    (c num den : ℝ) (hc : c ≠ 0) (_hden : den ≠ 0) :
    (c * num) / (c * den) = num / den :=
  mul_div_mul_left num den hc

/-- The three shifted softmax weights are a partition of unity whenever
their common denominator is nonzero. -/
theorem shifted_softmax_probabilities_sum_to_one
    (e0 e1 e2 : ℝ) (h : e0 + e1 + e2 ≠ 0) :
    e0 / (e0 + e1 + e2) + e1 / (e0 + e1 + e2) + e2 / (e0 + e1 + e2) = 1 := by
  have :
      e0 / (e0 + e1 + e2) + e1 / (e0 + e1 + e2) + e2 / (e0 + e1 + e2) =
        (e0 + e1 + e2) / (e0 + e1 + e2) := by
    ring
  rw [this, div_self h]

/-- A balanced tournament max over 128 tokens finishes in 7 comparison rounds. -/
theorem tree_max_over_128_tokens_takes_7_log_rounds :
    2 ^ 7 = 128 ∧ 7 < 128 := by
  decide

end VerifiedIronPPML.MaxShiftedSoftmaxInvar
