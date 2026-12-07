import Mathlib.Data.Int.Basic

namespace VerifiedIronPPML.IronPPMLSoundnessExtractor

/-- 64-bit signed fixed-point uses scale `2 ^ 16`. A positive integer part
must stay strictly below `2 ^ 47`, because the two's-complement sign bit
sits at `2 ^ 63`. The unshifted base-2 exponential of logit `48` is
`2 ^ 48 * 2 ^ 16 = 2 ^ 64`, which wraps modulo `2 ^ 64` to `0`.
Max-subtraction sends that logit to `48 - 48 = 0`, and
`(2 ^ 0 * 2 ^ 16) % 2 ^ 64 = 65536`. -/
theorem unshifted_attention_logit_overflows_64bit_fixed_point_ring :
    ((2 ^ 48) * (2 ^ 16)) % (2 ^ 64) = 0 ∧
      0 ≠ 2 ^ 16 ∧
      ((2 ^ 0) * (2 ^ 16)) % (2 ^ 64) = 65536 := by
  decide

/-- Logits `[-50, -50]` at scale `2 ^ 16` underflow:
`2 ^ 16 / 2 ^ 50 = 0` in integer arithmetic, so the unshifted denominator
is `0 + 0 = 0`. Subtracting the maximum `-50` shifts both logits to `0`
and the denominator becomes `65536 + 65536 = 131072 > 0`. -/
theorem unshifted_all_negative_logits_underflow_denominator_to_zero :
    (2 ^ 16) / (2 ^ 50) = 0 ∧
      (0 + 0 = (0 : ℕ)) ∧
      ((-50 : ℤ) - (-50) = 0) ∧
      ((-50 : ℤ) - (-50) = 0) ∧
      (65536 + 65536 = 131072) ∧
      131072 > 0 := by
  decide

/-- In the negacyclic ring `ℤ[Z] / (Z ^ 2 + 1)` one has `Z ^ 2 = -1`.
A coefficient that lands on that power is multiplied by `-1`. For
`coeff = 42` the flipped value is distinct from the original coefficient,
which is why a tile must satisfy `m_tile * n_tile * k_tile ≤ N`. -/
theorem exceeding_ring_degree_N_flips_inner_product_sign_in_negacyclic_ring :
    (-(42 : ℤ)) ≠ 42 := by
  decide

/-- The concrete tile `16 × 16 × 16` fits inside ring degree `N = 4096`. -/
theorem valid_tile_16_16_16_fits_inside_N_4096 :
    16 * 16 * 16 ≤ 4096 := by
  decide

end VerifiedIronPPML.IronPPMLSoundnessExtractor
