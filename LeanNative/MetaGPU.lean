import LeanNative.MetaGPU.Types
import LeanNative.MetaGPU.Interfaces

/-!
# Opt-in GPU `MetaM` Proof-Engine ABI Foundation (`LeanNative.MetaGPU`)

Re-exports the frozen `MGPU0002` binary constants, packed value layouts, and 19
decoupled subsystem contracts, together with six kernel-proved ABI soundness theorems
over tag round-trips, 128-bit bitfield isolation, and fixed per-job slab geometry.
-/

namespace LeanNative.MetaGPU

theorem levelTag_roundtrip_and_invalid_rejected :
    (∀ t : LevelTag, LevelTag.ofUInt64? t.toUInt64 = some t) ∧
    LevelTag.ofUInt64? 6 = none ∧
    LevelTag.ofUInt64? 15 = none :=
  ⟨fun t => by cases t <;> rfl, rfl, rfl⟩

theorem exprTag_roundtrip_and_invalid_rejected :
    (∀ t : ExprTag, ExprTag.ofUInt64? t.toUInt64 = some t) ∧
    ExprTag.ofUInt64? 12 = none ∧
    ExprTag.ofUInt64? 15 = none :=
  ⟨fun t => by cases t <;> rfl, rfl, rfl⟩

theorem metaTrapOp_roundtrip_and_invalid_rejected :
    (∀ op : MetaTrapOp, MetaTrapOp.ofUInt8? op.toUInt8 = some op) ∧
    MetaTrapOp.ofUInt8? 14 = none ∧
    MetaTrapOp.ofUInt8? 255 = none :=
  ⟨fun op => by
    cases op with
    | metaSynthInstance b => cases b <;> rfl
    | _ => rfl, rfl, rfl⟩

theorem packedExpr_bitfield_isolation_witness :
    let e := PackedExpr.pack .proj 0xF 0xFF 0xFFFF 0xFFFFFFFF 0xFFFFFFFF 0xFFFFFFFF
    let eAsym := PackedExpr.pack .bvar 0xFF 0xA5 0x39E7 0x12345678 0x9ABCDEF0 0xDEADBEEF
    e.tag? = some .proj ∧
    e.subKind = 0xF ∧
    e.flags = 0xFF ∧
    e.hash16 = 0xFFFF ∧
    e.a = 0xFFFFFFFF ∧
    e.b = 0xFFFFFFFF ∧
    e.c = 0xFFFFFFFF ∧
    eAsym.tag? = some .bvar ∧
    eAsym.subKind = 0xF ∧
    eAsym.flags = 0xA5 ∧
    eAsym.hash16 = 0x39E7 ∧
    eAsym.a = 0x12345678 ∧
    eAsym.b = 0x9ABCDEF0 ∧
    eAsym.c = 0xDEADBEEF := by
  decide

theorem packedFlatOp_bitfield_isolation_witness :
    let p := PackedFlatOp.pack 0xFF 0xFF 0xFFFF 0xFFFF 0xFFFF 0xFFFFFFFF 0xFFFFFFFF
    let pAsym := PackedFlatOp.pack MgpuABI.opTrapMetaM 0x04 0x1234 0x5678 0x9ABC 0x13579BDF 0x2468ACE0
    p.opcode = 0xFF ∧
    p.subOp = 0xFF ∧
    p.dst = 0xFFFF ∧
    p.a0 = 0xFFFF ∧
    p.a1 = 0xFFFF ∧
    p.w0 = 0xFFFFFFFF ∧
    p.w1 = 0xFFFFFFFF ∧
    pAsym.opcode = MgpuABI.opTrapMetaM ∧
    pAsym.subOp = 0x04 ∧
    pAsym.dst = 0x1234 ∧
    pAsym.a0 = 0x5678 ∧
    pAsym.a1 = 0x9ABC ∧
    pAsym.w0 = 0x13579BDF ∧
    pAsym.w1 = 0x2468ACE0 := by
  decide

theorem mgpuABI_layout_alignment_and_slab_bounds :
    MgpuABI.payloadStartOffset = 320 ∧
    MgpuABI.payloadStartOffset = MgpuABI.sectionDirOffset + MgpuABI.sectionCount * MgpuABI.sectionEntryBytes ∧
    MgpuABI.jobSlabBytes = 74752 ∧
    MgpuABI.jobSlabBytes % 16 = 0 ∧
    MgpuABI.jobOffExprLo < MgpuABI.jobOffExprHi ∧
    MgpuABI.jobOffHeap < MgpuABI.jobOffRpcWitness ∧
    MgpuABI.jobOffRpcWitness < MgpuABI.jobSlabBytes := by
  decide

end LeanNative.MetaGPU
