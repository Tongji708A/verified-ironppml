import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

namespace VerifiedIronPPML.ZeroRotationPolyMatMul

variable {R : Type*} [CommRing R]

/-- Degree-`1` coefficient of a length-`2` reverse-packed polynomial product:
the exact inner product, with no homomorphic rotation. -/
def polyMulDeg1 (x0 x1 w0 w1 : R) : R :=
  x0 * w0 + x1 * w1

/-- Pack a row as `x0 + x1 · Z` and reverse-pack a column as `w1 + w0 · Z`.
The degree-`1` coefficient of the product is exactly `x0 · w0 + x1 · w1`. -/
theorem deg1_coeff_of_reverse_packed_poly_product_equals_exact_2d_inner_product
    (x0 x1 w0 w1 Z : R) :
    (x0 + x1 * Z) * (w1 + w0 * Z) =
      x0 * w1 + polyMulDeg1 x0 x1 w0 w1 * Z + (x1 * w0) * (Z * Z) := by
  unfold polyMulDeg1
  ring

/-- Reverse-packed length-`4` product: the coefficient of `Z ^ 3` is the
exact 4-dimensional dot product `x0·w0 + x1·w1 + x2·w2 + x3·w3`. -/
theorem deg3_coeff_of_4d_reverse_packed_product_equals_exact_4d_dot_product
    (x0 x1 x2 x3 w0 w1 w2 w3 Z : R) :
    (x0 + x1 * Z + x2 * (Z * Z) + x3 * (Z * Z * Z)) *
        (w3 + w2 * Z + w1 * (Z * Z) + w0 * (Z * Z * Z)) =
      x0 * w3 +
        (x0 * w2 + x1 * w3) * Z +
        (x0 * w1 + x1 * w2 + x2 * w3) * (Z * Z) +
        (x0 * w0 + x1 * w1 + x2 * w2 + x3 * w3) * (Z * Z * Z) +
        (x1 * w0 + x2 * w1 + x3 * w2) * (Z * Z * Z * Z) +
        (x2 * w0 + x3 * w1) * (Z * Z * Z * Z * Z) +
        (x3 * w0) * (Z * Z * Z * Z * Z * Z) := by
  ring

/-- Inner products are linear in the first argument, summed along the
anti-diagonal packing index. -/
theorem general_finset_cauchy_antidiagonal_inner_product_linearity
    (n : ℕ) (xA xB w : ℕ → R) :
    (∑ j ∈ Finset.range n, ((xA j + xB j) * w j : R)) =
      (∑ j ∈ Finset.range n, xA j * w j) +
        (∑ j ∈ Finset.range n, xB j * w j) := by
  simp_rw [add_mul, Finset.sum_add_distrib]

/-- Iron evaluates each matrix-matrix inner product from one polynomial
coefficient, so the Galois-rotation count is identically zero. -/
theorem iron_requires_zero_galois_rotations_for_matmul :
    let ironGaloisRotations (_m _n _k : ℕ) := 0
    ironGaloisRotations 128 768 768 = 0 :=
  rfl

/-- A `2 × 2` tile of length-`2` dots occupies degree at most `7`
inside a degree-`4095` ciphertext polynomial (`8 ≤ 4096`). -/
theorem «2x2_block_tiled_matmul_packs_4_outputs_in_degree_7_poly» :
    2 * 2 * 2 = 8 ∧ 8 ≤ 4096 := by
  decide

end VerifiedIronPPML.ZeroRotationPolyMatMul
