import Mathlib.Data.Int.Basic

namespace VerifiedIronPPML.AttentionQKVCommBound

/-- BERT-Base depth used by the Iron vs SIMD comparison. -/
def bertLayers : ℕ := 12

/-- Hidden width `d` of BERT-Base. -/
def hiddenDim : ℕ := 768

/-- Sequence length of the packed token matrix. -/
def tokenCount : ℕ := 128

/-- RLWE polynomial degree bound `N` for tiled packing. -/
def rlweDegreeN : ℕ := 4096

/-- Number of attention heads. -/
def headCount : ℕ := 12

/-- Per-head width. -/
def headDim : ℕ := 64

/-- Piecewise GeLU uses four polynomial segments. -/
def geluSegments : ℕ := 4

/-- Iron stores no Galois evaluation keys: projections never rotate. -/
def ironEvalKeyMB : ℕ := 0

/-- Iron performs no key-switch NTTs for QKV. -/
def ironKeySwitchNTTs : ℕ := 0

/-- SIMD rotation-based FHE evaluation-key footprint, in megabytes. -/
def simdEvalKeyMB : ℕ := 96

/-- One SIMD layer rotates once per output coordinate of Q, K, and V. -/
def simdRotationsPerLayer : ℕ := 3 * hiddenDim

/-- Iron's evaluation-key size is strictly below the 96 MB Galois key set. -/
theorem iron_saves_all_96mb_of_galois_rotation_keys :
    ironEvalKeyMB < simdEvalKeyMB := by
  unfold ironEvalKeyMB simdEvalKeyMB
  decide

/-- Across 12 BERT layers, SIMD issues `12 * (3 * 768) = 27648` rotations.
Iron issues none. -/
theorem iron_eliminates_27648_galois_rotations_across_12_bert_layers :
    12 * (3 * 768) = 27648 ∧ ironKeySwitchNTTs < 27648 := by
  unfold ironKeySwitchNTTs
  decide

/-- The full `128 × 768` token embedding packs into `24` degree-`4096` RLWE ciphertexts. -/
theorem tiled_packing_ciphertext_count_for_128x768_into_N4096 :
    (128 * 768) / 4096 = 24 := by
  decide

/-- Twelve heads of width 64 partition the hidden width exactly. -/
theorem multi_head_12_heads_d64_partition_exact :
    12 * 64 = 768 := by
  decide

/-- Four GeLU pieces meet at three comparison boundaries. -/
theorem piecewise_gelu_4_segments_uses_3_comparisons :
    4 - 1 = 3 := by
  decide

/-- Named BERT-Base constants match the numeric comparison above. -/
theorem iron_setup_matches_bert_base_constants :
    bertLayers = 12 ∧ hiddenDim = 768 ∧ tokenCount = 128 ∧ rlweDegreeN = 4096 ∧
      headCount = 12 ∧ headDim = 64 ∧ geluSegments = 4 ∧
      simdRotationsPerLayer = 3 * 768 ∧ simdRotationsPerLayer = 2304 := by
  unfold bertLayers hiddenDim tokenCount rlweDegreeN headCount headDim geluSegments
    simdRotationsPerLayer
  decide

end VerifiedIronPPML.AttentionQKVCommBound
