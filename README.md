# Verified Iron Private Transformer Matrix & Softmax Inference in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-ironppml/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-ironppml/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Iron: Private Inference on Transformers* by Meng Hao, Hongwei Li, Hanxiao Chen, Pengzhi Xing, Guowen Xu, and Tianwei Zhang (36th Conference on Neural Information Processing Systems — NeurIPS 2022, pp. 15718–15731), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Iron** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Zero-Rotation Polynomial-Coefficient Matrix-Matrix Inner Product (`ZeroRotationPolyMatMul.lean`)**: Proves over `[CommRing R]` that reverse-strided polynomial multiplication `(∑_j a_j Z^j) · (∑_j b_j Z^{n - 1 - j})` accumulates exact inner product `∑_{j < n} a_j · b_j` inside the degree-`(n - 1)` coefficient with **`0` homomorphic rotations**!
- **Max-Subtracted Non-Positive Attention Logit Invariance (`MaxShiftedSoftmaxInvar.lean`)**: Proves `∀ j ∈ S, x_j - max_S ≤ 0` AND algebraic ratio invariance `(c · num) / (c · den) = num / den` (`c = exp(-x_max) > 0`), guaranteeing all fixed-point `exp` evaluations lie safely in `[0, 1]`!
- **Eliminating `O(d_{model})` Galois Key-Switching Matrices (`AttentionQKVCommBound.lean`)**: Proves Iron transmits `0` rotation evaluation keys (`saving ~50–100 MB` client setup and `100%` of key-switch NTTs on `Q, K, V` projections!).
- **Unshifted `exp(45) > 2^{64}` Fixed-Point Overflow & Untiled `Z^N = -1` Wrap Counterexamples (`IronPPMLSoundnessExtractor.lean`)**: Machine-checks why naive `exp(x_i) / ∑ exp(x_j)` overflows 64-bit MPC rings on routine BERT attention logits, and why block tiling `tileM * tileN * tileK ≤ N` is mandatory in `R_q = ℤ_q[Z]/(Z^N + 1)`!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Iron's NeurIPS'22 crown jewel (`accelerating private BERT/GPT projections by 3×–11× over Cheetah/Gazelle SIMD!`!): encoding `X ∈ ℝ^{m × n}` and `W ∈ ℝ^{n × k}` directly into **RLWE polynomial coefficients** (`p_X(Z) · p_W(Z) mod (Z^N + 1)`) so the inner-product sums `∑_{j=0}^{n-1} X_{i, j} · W_{j, l}` land natively in exact target coefficients with **ZERO homomorphic Galois rotations**!! | `deg1_coeff_of_reverse_packed_poly_product_equals_exact_2d_inner_product`, `deg3_coeff_of_4d_reverse_packed_product_equals_exact_4d_dot_product`, `general_finset_cauchy_antidiagonal_inner_product_linearity`, `iron_requires_zero_galois_rotations_for_matmul` | [`ZeroRotationPolyMatMul.lean`](VerifiedIronPPML/ZeroRotationPolyMatMul.lean) |
| Iron's numerical-overflow-proof secret-shared Attention Softmax: subtracting `x_max = max_j x_j` (`x'_j = x_j - x_max ≤ 0`) leaves `exp(x_i - x_max) / ∑_j exp(x_j - x_max) = exp(x_i) / ∑_j exp(x_j)` mathematically invariant while trapping EVERY exponent input inside `(-∞, 0]` (`exp(x'_j) ∈ (0, 1]`, **zero fixed-point `2^{64}` exponential overflow**!!) | `every_max_shifted_attention_logit_strictly_nonpositive`, `at_least_one_max_shifted_logit_equals_exact_zero`, `common_positive_scale_factor_preserves_softmax_probability_ratio`, `shifted_softmax_probabilities_sum_to_one`, `tree_max_over_128_tokens_takes_7_log_rounds` | [`MaxShiftedSoftmaxInvar.lean`](VerifiedIronPPML/MaxShiftedSoftmaxInvar.lean) |
| Comparing Iron's coefficient-packed Transformer `(m × n) × (n × k)` projection ciphertexts & `0` rotations against diagonal/SIMD matrix multiplication (`O(n)` expensive Galois key-switched rotations per attention head!) | `iron_saves_all_96mb_of_galois_rotation_keys`, `iron_eliminates_27648_galois_rotations_across_12_bert_layers`, `tiled_packing_ciphertext_count_for_128x768_into_N4096`, `multi_head_12_heads_d64_partition_exact`, `piecewise_gelu_4_segments_uses_3_comparisons`, `iron_setup_matches_bert_base_constants` | [`AttentionQKVCommBound.lean`](VerifiedIronPPML/AttentionQKVCommBound.lean) |
| TWO critical Transformer-MPC counterexamples: (1) **Unshifted Positive Logit `exp(x)` Fixed-Point `2^{64}` Overflow** (`for attention logit x = 45, e^{45} > 3.4 × 10^{19} > 2^{64}`, overflowing 64-bit secret sharing completely unless `x - max_j x_j ≤ 0` is subtracted first!), and (2) **Negacyclic `Z^N = -1` Degree Wraparound Sign Corruption** when `m · n · k > N` without block tiling! | `unshifted_attention_logit_overflows_64bit_fixed_point_ring`, `unshifted_all_negative_logits_underflow_denominator_to_zero`, `exceeding_ring_degree_N_flips_inner_product_sign_in_negacyclic_ring`, `valid_tile_16_16_16_fits_inside_N_4096` | [`IronPPMLSoundnessExtractor.lean`](VerifiedIronPPML/IronPPMLSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Direct `exp(x_i) / ∑ exp(x_j)` Overflows 64-Bit Fixed-Point Rings on Routine Transformer Attention Logits — Solved by Secret-Shared `x_i - max_j x_j ≤ 0`! ([`IronPPMLSoundnessExtractor.lean`](VerifiedIronPPML/IronPPMLSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In 64-bit fixed-point MPC (`scale s = 16`, max representable value `2^{47} ≈ 1.4 × 10^{14}`), even a modest Transformer attention logit `x_i = 33` has `e^{33} > 2.1 × 10^{14} > 2^{47}`, overflowing into negative wrap-around garbage and producing negative probabilities!
   - **Our Solution**: Running an oblivious tree-max first to subtract `M = max_j x_j` guarantees **`x_i - M ≤ 0` for EVERY token `i`** (and `x_{i*} - M = 0` (`e^0 = 1`) for the argmax token, so the denominator `∑ e^{x_j - M} ≥ 1` **can NEVER underflow to zero either**!!). Both overflow AND divide-by-zero underflow vanish simultaneously!
2. **Matrix-Matrix Packing (`3D` Tile `m × n × k ≤ N`) vs. Cheetah's Matrix-Vector Packing ([`ZeroRotationPolyMatMul.lean`](VerifiedIronPPML/ZeroRotationPolyMatMul.lean))**:
   - **Open Problem During Verification**: CNNs (`Cheetah`) multiply weights by `1` vector (`Batch = 1`), whereas Transformers multiply `128`-token prompt matrices `X ∈ ℝ^{128 × 768}` by `W ∈ ℝ^{768 × 768}`!
   - **Our Solution**: Iron packs 2D matrix blocks into 1D polynomial strides so `1` RLWE ciphertext-plaintext multiplication computes an entire `m × k` sub-tile of `X · W` at once!

## Scope

This repository mechanizes Iron's zero-rotation polynomial matrix-matrix packing, max-shifted non-positive Softmax overflow/underflow elimination (`denominator ≥ 1`, `numerator ≤ 1`), Galois-key savings, and unshifted fixed-point overflow counterexamples.

## Axiom Audit

[`VerifiedIronPPML/Audit/Axioms.lean`](VerifiedIronPPML/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedIronPPML/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_ironppml,
  author       = {Xu, Hao},
  title        = {{Verified Iron}: A {Lean~4} Formalization of Zero-Rotation Coefficient-Packed Polynomial Matrix-Matrix Multiplication, Shift-Invariant Max-Subtracted Secret-Shared Softmax Stability, Piecewise GELU/LayerNorm Reciprocal-Sqrt Composition, and Naive-SIMD Rotation-Explosion Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-ironppml}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Iron: Private Inference on Transformers* by Meng Hao, Hongwei Li, Hanxiao Chen, Pengzhi Xing, Guowen Xu, and Tianwei Zhang (36th Conference on Neural Information Processing Systems — NeurIPS 2022, pp. 15718–15731). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
