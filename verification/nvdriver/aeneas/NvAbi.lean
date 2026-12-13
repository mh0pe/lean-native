-- Aeneas export with mutable enumeration modeled by model_abi.py.
-- [nv_rs_abi]
module
public import Aeneas
@[expose] public section
open Aeneas Aeneas.Std Result ControlFlow Error
set_option linter.dupNamespace false
set_option linter.hashCommand false
set_option linter.unusedVariables false
set_option linter.style.whitespace false
set_option linter.style.setOption false
set_option linter.style.longLine false
set_option linter.internalConstructors false

/- You can set the `maxHeartbeats` value with the `-max-heartbeats` CLI option -/
set_option maxHeartbeats 1000000

/- You can set the `maxRecDepth` value with the `-max-recdepth` CLI option -/
set_option maxRecDepth 2048

namespace nv_rs_abi

abbrev MutEnum (T : Type) := core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut T)

/-- Move ownership of the final iterator back to the borrowed slice. -/
def enumerateMut {T : Type} (it : core.slice.iter.IterMut T) :
    Result (MutEnum T × (MutEnum T → core.slice.iter.IterMut T)) :=
  ok (⟨it, 0#usize⟩, fun e => e.iter)

/-- Preserve the write-back continuation for the original index on both exits. -/
def nextMut {T : Type} (e : MutEnum T) :
    Result (Option (Std.Usize × T) × MutEnum T ×
      (MutEnum T → Option (Std.Usize × T) → MutEnum T)) := do
  let (x, it, put) ← core.slice.iter.IteratorIterMut.next e.iter
  let back := fun (rest : MutEnum T) (y : Option (Std.Usize × T)) =>
    { rest with iter := put rest.iter (y.map Prod.snd) }
  match x with
  | none => ok (none, ⟨it, e.count⟩, back)
  | some v =>
    let n ← e.count + 1#usize
    ok (some (e.count, v), ⟨it, n⟩, back)

/-- [nv_rs_abi::WireError]
    Source: 'src/common/abi/src/lib.rs', lines 6:0-8:1
    Visibility: public -/
@[discriminant isize]
inductive WireError where
| Length : Std.Usize → Std.Usize → WireError

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::WireError}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 5:9-5:14
    Visibility: public -/
def WireError.Insts.CoreCloneClone.clone
  (self : WireError) : Result WireError := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::WireError}]
    Source: 'src/common/abi/src/lib.rs', lines 5:9-5:14 -/
@[reducible]
def WireError.Insts.CoreCloneClone : core.clone.Clone WireError := {
  clone := WireError.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::WireError}]
    Source: 'src/common/abi/src/lib.rs', lines 5:16-5:20 -/
@[reducible]
def WireError.Insts.CoreMarkerCopy : core.marker.Copy WireError := {
  cloneInst := WireError.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::WireError}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 5:22-5:27
    Visibility: public -/
def WireError.Insts.CoreFmtDebug.fmt
  (self : WireError) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let ⟨ __self_0, __self_1 ⟩ := self
  let __self_01 := Dyn.mk _ core.fmt.DebugUsize __self_0
  let __self_11 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugUsize) __self_1
  core.fmt.Formatter.debug_struct_field2_finish f (toStr
    "Length expected actual") __self_01 __self_11

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::WireError}]
    Source: 'src/common/abi/src/lib.rs', lines 5:22-5:27 -/
@[reducible]
def WireError.Insts.CoreFmtDebug : core.fmt.Debug WireError := {
  fmt := WireError.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::WireError> for nv_rs_abi::WireError}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 5:29-5:38
    Visibility: public -/
def WireError.Insts.CoreCmpPartialEqWireError.eq
  (self : WireError) (other : WireError) : Result Bool := do
  let ⟨ __self_0, __self_1 ⟩ := self
  let ⟨ __arg1_0, __arg1_1 ⟩ := other
  let b ← lift (core.cmp.impls.PartialEqUsize.eq __self_0 __arg1_0)
  if b
  then lift (core.cmp.impls.PartialEqUsize.eq __self_1 __arg1_1)
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::WireError> for nv_rs_abi::WireError}]
    Source: 'src/common/abi/src/lib.rs', lines 5:29-5:38 -/
@[reducible]
def WireError.Insts.CoreCmpPartialEqWireError : core.cmp.PartialEq WireError
  WireError := {
  eq := WireError.Insts.CoreCmpPartialEqWireError.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::WireError}]
    Source: 'src/common/abi/src/lib.rs', lines 5:29-5:38 -/
@[reducible]
def WireError.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq WireError := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::WireError}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 5:40-5:42
    Visibility: public -/
def WireError.Insts.CoreCmpEq.assert_fields_are_eq
  (self : WireError) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::WireError}]
    Source: 'src/common/abi/src/lib.rs', lines 5:40-5:42 -/
@[reducible]
def WireError.Insts.CoreCmpEq : core.cmp.Eq WireError := {
  partialEqInst := WireError.Insts.CoreCmpPartialEqWireError
  assert_fields_are_eq := WireError.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- Trait declaration: [nv_rs_abi::Wire]
    Source: 'src/common/abi/src/lib.rs', lines 9:0-13:1
    Visibility: public -/
structure Wire (Self : Type _) where
  SIZE : Result Std.Usize
  decode : Slice Std.U8 → Result (core.result.Result Self WireError)
  encode : Self → Slice Std.U8 → Result ((core.result.Result Unit
    WireError) × (Slice Std.U8))

/-- [nv_rs_abi::check]:
    Source: 'src/common/abi/src/lib.rs', lines 14:0-23:1 -/
def check
  (bytes : Slice Std.U8) (expected : Std.Usize) :
  Result (core.result.Result Unit WireError)
  := do
  let i := Slice.len bytes
  if i = expected
  then ok (core.result.Result.Ok ())
  else
    let i1 := Slice.len bytes
    ok (core.result.Result.Err (WireError.Length expected i1))

/-- [nv_rs_abi::NvStatus]
    Source: 'src/common/abi/src/lib.rs', lines 26:0-26:29
    Visibility: public -/
@[reducible]
def NvStatus := Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::NvStatus}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 24:9-24:14
    Visibility: public -/
def NvStatus.Insts.CoreCloneClone.clone
  (self : NvStatus) : Result NvStatus := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::NvStatus}]
    Source: 'src/common/abi/src/lib.rs', lines 24:9-24:14 -/
@[reducible]
def NvStatus.Insts.CoreCloneClone : core.clone.Clone NvStatus := {
  clone := NvStatus.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::NvStatus}]
    Source: 'src/common/abi/src/lib.rs', lines 24:16-24:20 -/
@[reducible]
def NvStatus.Insts.CoreMarkerCopy : core.marker.Copy NvStatus := {
  cloneInst := NvStatus.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::NvStatus}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 24:22-24:27
    Visibility: public -/
def NvStatus.Insts.CoreFmtDebug.fmt
  (self : NvStatus) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self
  core.fmt.Formatter.debug_struct_field1_finish f (toStr "NvStatus") dyn

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::NvStatus}]
    Source: 'src/common/abi/src/lib.rs', lines 24:22-24:27 -/
@[reducible]
def NvStatus.Insts.CoreFmtDebug : core.fmt.Debug NvStatus := {
  fmt := NvStatus.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::NvStatus> for nv_rs_abi::NvStatus}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 24:29-24:38
    Visibility: public -/
def NvStatus.Insts.CoreCmpPartialEqNvStatus.eq
  (self : NvStatus) (other : NvStatus) : Result Bool := do
  ok (self = other)

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::NvStatus> for nv_rs_abi::NvStatus}]
    Source: 'src/common/abi/src/lib.rs', lines 24:29-24:38 -/
@[reducible]
def NvStatus.Insts.CoreCmpPartialEqNvStatus : core.cmp.PartialEq NvStatus
  NvStatus := {
  eq := NvStatus.Insts.CoreCmpPartialEqNvStatus.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::NvStatus}]
    Source: 'src/common/abi/src/lib.rs', lines 24:29-24:38 -/
@[reducible]
def NvStatus.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq NvStatus := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::NvStatus}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 24:40-24:42
    Visibility: public -/
def NvStatus.Insts.CoreCmpEq.assert_fields_are_eq
  (self : NvStatus) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::NvStatus}]
    Source: 'src/common/abi/src/lib.rs', lines 24:40-24:42 -/
@[reducible]
def NvStatus.Insts.CoreCmpEq : core.cmp.Eq NvStatus := {
  partialEqInst := NvStatus.Insts.CoreCmpPartialEqNvStatus
  assert_fields_are_eq := NvStatus.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{nv_rs_abi::NvStatus}::OK]
    Source: 'src/common/abi/src/lib.rs', lines 28:4-28:33
    Visibility: public -/
@[global_simps, irreducible] def NvStatus.OK : NvStatus := 0#u32

/-- [nv_rs_abi::{nv_rs_abi::NvStatus}::INVALID_ARGUMENT]
    Source: 'src/common/abi/src/lib.rs', lines 29:4-29:50
    Visibility: public -/
@[global_simps, irreducible] def NvStatus.INVALID_ARGUMENT : NvStatus := 31#u32

/-- [nv_rs_abi::{nv_rs_abi::NvStatus}::INVALID_CLASS]
    Source: 'src/common/abi/src/lib.rs', lines 30:4-30:47
    Visibility: public -/
@[global_simps, irreducible] def NvStatus.INVALID_CLASS : NvStatus := 34#u32

/-- [nv_rs_abi::{nv_rs_abi::NvStatus}::INVALID_LOCK_STATE]
    Source: 'src/common/abi/src/lib.rs', lines 31:4-31:52
    Visibility: public -/
@[global_simps, irreducible]
def NvStatus.INVALID_LOCK_STATE : NvStatus := 47#u32

/-- [nv_rs_abi::{nv_rs_abi::NvStatus}::INSUFFICIENT_RESOURCES]
    Source: 'src/common/abi/src/lib.rs', lines 32:4-32:56
    Visibility: public -/
@[global_simps, irreducible]
def NvStatus.INSUFFICIENT_RESOURCES : NvStatus := 26#u32

/-- [nv_rs_abi::{nv_rs_abi::NvStatus}::NOT_SUPPORTED]
    Source: 'src/common/abi/src/lib.rs', lines 33:4-33:47
    Visibility: public -/
@[global_simps, irreducible] def NvStatus.NOT_SUPPORTED : NvStatus := 86#u32

/-- [nv_rs_abi::{nv_rs_abi::NvStatus}::STATE_IN_USE]
    Source: 'src/common/abi/src/lib.rs', lines 34:4-34:46
    Visibility: public -/
@[global_simps, irreducible] def NvStatus.STATE_IN_USE : NvStatus := 99#u32

/-- [nv_rs_abi::RM_CONTROL_IOCTL]
    Source: 'src/common/abi/src/lib.rs', lines 36:0-36:45
    Visibility: public -/
@[global_simps, irreducible] def RM_CONTROL_IOCTL : Std.U32 := 3223340586#u32

/-- [nv_rs_abi::RM_ALLOC_IOCTL]
    Source: 'src/common/abi/src/lib.rs', lines 37:0-37:43
    Visibility: public -/
@[global_simps, irreducible] def RM_ALLOC_IOCTL : Std.U32 := 3224389163#u32

/-- [nv_rs_abi::RM_FREE_IOCTL]
    Source: 'src/common/abi/src/lib.rs', lines 38:0-38:42
    Visibility: public -/
@[global_simps, irreducible] def RM_FREE_IOCTL : Std.U32 := 3222292009#u32

/-- [nv_rs_abi::DRIVER_VERSION]
    Source: 'src/common/abi/src/lib.rs', lines 39:0-39:48
    Visibility: public -/
@[global_simps, irreducible]
def DRIVER_VERSION : Slice Std.U8 :=
  Array.to_slice
    (Array.make 10#usize [
      53#u8, 56#u8, 48#u8, 46#u8, 49#u8, 55#u8, 56#u8, 46#u8, 48#u8, 52#u8
      ])

/-- [nv_rs_abi::PciInfo]
    Source: 'src/common/abi/src/lib.rs', lines 43:0-50:1
    Visibility: public -/
structure PciInfo where
  domain : Std.U32
  bus : Std.U8
  slot : Std.U8
  function : Std.U8
  vendor_id : Std.U16
  device_id : Std.U16

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::PciInfo}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 41:9-41:14
    Visibility: public -/
def PciInfo.Insts.CoreCloneClone.clone (self : PciInfo) : Result PciInfo := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::PciInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 41:9-41:14 -/
@[reducible]
def PciInfo.Insts.CoreCloneClone : core.clone.Clone PciInfo := {
  clone := PciInfo.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::PciInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 41:16-41:20 -/
@[reducible]
def PciInfo.Insts.CoreMarkerCopy : core.marker.Copy PciInfo := {
  cloneInst := PciInfo.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::PciInfo}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 41:22-41:27
    Visibility: public -/
def PciInfo.Insts.CoreFmtDebug.fmt
  (self : PciInfo) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.domain
  let dyn1 := Dyn.mk _ core.fmt.DebugU8 self.bus
  let dyn2 := Dyn.mk _ core.fmt.DebugU8 self.slot
  let dyn3 := Dyn.mk _ core.fmt.DebugU8 self.function
  let dyn4 := Dyn.mk _ core.fmt.DebugU16 self.vendor_id
  let dyn5 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU16) self.device_id
  let s :=
    Array.to_slice (Array.make 6#usize [ dyn, dyn1, dyn2, dyn3, dyn4, dyn5 ])
  core.fmt.Formatter.debug_struct_fields_finish f (toStr
    "PciInfo domain bus slot function vendor_id device_id") s

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::PciInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 41:22-41:27 -/
@[reducible]
def PciInfo.Insts.CoreFmtDebug : core.fmt.Debug PciInfo := {
  fmt := PciInfo.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::PciInfo> for nv_rs_abi::PciInfo}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 41:29-41:38
    Visibility: public -/
def PciInfo.Insts.CoreCmpPartialEqPciInfo.eq
  (self : PciInfo) (other : PciInfo) : Result Bool := do
  if self.domain = other.domain
  then
    if self.bus = other.bus
    then
      if self.slot = other.slot
      then
        if self.function = other.function
        then
          if self.vendor_id = other.vendor_id
          then ok (self.device_id = other.device_id)
          else ok false
        else ok false
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::PciInfo> for nv_rs_abi::PciInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 41:29-41:38 -/
@[reducible]
def PciInfo.Insts.CoreCmpPartialEqPciInfo : core.cmp.PartialEq PciInfo PciInfo
  := {
  eq := PciInfo.Insts.CoreCmpPartialEqPciInfo.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::PciInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 41:29-41:38 -/
@[reducible]
def PciInfo.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq PciInfo := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::PciInfo}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 41:40-41:42
    Visibility: public -/
def PciInfo.Insts.CoreCmpEq.assert_fields_are_eq
  (self : PciInfo) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::PciInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 41:40-41:42 -/
@[reducible]
def PciInfo.Insts.CoreCmpEq : core.cmp.Eq PciInfo := {
  partialEqInst := PciInfo.Insts.CoreCmpPartialEqPciInfo
  assert_fields_are_eq := PciInfo.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::PciInfo}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 52:4-52:27
    Visibility: public -/
@[global_simps, irreducible]
def PciInfo.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 12#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::PciInfo}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 70:4-80:5
    Visibility: public -/
def PciInfo.Insts.Nv_rs_abiWire.encode
  (self : PciInfo) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes PciInfo.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.domain)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 5#usize }
    let a1 ← lift (core.num.U8.to_le_bytes self.bus)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 5#usize, «end» := 6#usize }
    let a2 ← lift (core.num.U8.to_le_bytes self.slot)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    let (s9, index_mut_back3) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
        { start := 6#usize, «end» := 7#usize }
    let a3 ← lift (core.num.U8.to_le_bytes self.function)
    let s10 ← lift (Array.to_slice a3)
    let s11 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s9 s10
    let bytes5 := index_mut_back3 s11
    let (s12, index_mut_back4) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes5
        { start := 8#usize, «end» := 10#usize }
    let a4 ← lift (core.num.U16.to_le_bytes self.vendor_id)
    let s13 ← lift (Array.to_slice a4)
    let s14 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s12 s13
    let bytes6 := index_mut_back4 s14
    let (s15, index_mut_back5) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes6
        { start := 10#usize, «end» := 12#usize }
    let a5 ← lift (core.num.U16.to_le_bytes self.device_id)
    let s16 ← lift (Array.to_slice a5)
    let s17 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s15 s16
    let bytes7 := index_mut_back5 s17
    ok (core.result.Result.Ok (), bytes7)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::PciInfo}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 53:4-69:5
    Visibility: public -/
def PciInfo.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) : Result (core.result.Result PciInfo WireError) := do
  let r ← check bytes PciInfo.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let domain ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 5#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let bus ← lift (core.num.U8.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 5#usize, «end» := 6#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let slot ← lift (core.num.U8.from_le_bytes a2)
    let s3 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 6#usize, «end» := 7#usize }
    let r4 ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s3
    let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
    let function ← lift (core.num.U8.from_le_bytes a3)
    let s4 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 10#usize }
    let r5 ←
      core.array.TryFromArrayCopySlice.try_from 2#usize core.marker.CopyU8 s4
    let a4 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r5
    let vendor_id ← lift (core.num.U16.from_le_bytes a4)
    let s5 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 10#usize, «end» := 12#usize }
    let r6 ←
      core.array.TryFromArrayCopySlice.try_from 2#usize core.marker.CopyU8 s5
    let a5 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r6
    let device_id ← lift (core.num.U16.from_le_bytes a5)
    ok (core.result.Result.Ok
      { domain, bus, slot, function, vendor_id, device_id })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      PciInfo (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::PciInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 51:0-81:1 -/
@[reducible]
def PciInfo.Insts.Nv_rs_abiWire : Wire PciInfo := {
  SIZE := ok PciInfo.Insts.Nv_rs_abiWire.SIZE
  decode := PciInfo.Insts.Nv_rs_abiWire.decode
  encode := PciInfo.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::IoctlXfer]
    Source: 'src/common/abi/src/lib.rs', lines 84:0-88:1
    Visibility: public -/
structure IoctlXfer where
  cmd : Std.U32
  size : Std.U32
  ptr : Std.U64

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::IoctlXfer}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 82:9-82:14
    Visibility: public -/
def IoctlXfer.Insts.CoreCloneClone.clone
  (self : IoctlXfer) : Result IoctlXfer := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::IoctlXfer}]
    Source: 'src/common/abi/src/lib.rs', lines 82:9-82:14 -/
@[reducible]
def IoctlXfer.Insts.CoreCloneClone : core.clone.Clone IoctlXfer := {
  clone := IoctlXfer.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::IoctlXfer}]
    Source: 'src/common/abi/src/lib.rs', lines 82:16-82:20 -/
@[reducible]
def IoctlXfer.Insts.CoreMarkerCopy : core.marker.Copy IoctlXfer := {
  cloneInst := IoctlXfer.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::IoctlXfer}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 82:22-82:27
    Visibility: public -/
def IoctlXfer.Insts.CoreFmtDebug.fmt
  (self : IoctlXfer) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.cmd
  let dyn1 := Dyn.mk _ core.fmt.DebugU32 self.size
  let dyn2 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU64) self.ptr
  core.fmt.Formatter.debug_struct_field3_finish f (toStr
    "IoctlXfer cmd size ptr") dyn dyn1 dyn2

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::IoctlXfer}]
    Source: 'src/common/abi/src/lib.rs', lines 82:22-82:27 -/
@[reducible]
def IoctlXfer.Insts.CoreFmtDebug : core.fmt.Debug IoctlXfer := {
  fmt := IoctlXfer.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::IoctlXfer> for nv_rs_abi::IoctlXfer}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 82:29-82:38
    Visibility: public -/
def IoctlXfer.Insts.CoreCmpPartialEqIoctlXfer.eq
  (self : IoctlXfer) (other : IoctlXfer) : Result Bool := do
  if self.cmd = other.cmd
  then if self.size = other.size
       then ok (self.ptr = other.ptr)
       else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::IoctlXfer> for nv_rs_abi::IoctlXfer}]
    Source: 'src/common/abi/src/lib.rs', lines 82:29-82:38 -/
@[reducible]
def IoctlXfer.Insts.CoreCmpPartialEqIoctlXfer : core.cmp.PartialEq IoctlXfer
  IoctlXfer := {
  eq := IoctlXfer.Insts.CoreCmpPartialEqIoctlXfer.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::IoctlXfer}]
    Source: 'src/common/abi/src/lib.rs', lines 82:29-82:38 -/
@[reducible]
def IoctlXfer.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq IoctlXfer := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::IoctlXfer}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 82:40-82:42
    Visibility: public -/
def IoctlXfer.Insts.CoreCmpEq.assert_fields_are_eq
  (self : IoctlXfer) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::IoctlXfer}]
    Source: 'src/common/abi/src/lib.rs', lines 82:40-82:42 -/
@[reducible]
def IoctlXfer.Insts.CoreCmpEq : core.cmp.Eq IoctlXfer := {
  partialEqInst := IoctlXfer.Insts.CoreCmpPartialEqIoctlXfer
  assert_fields_are_eq := IoctlXfer.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::IoctlXfer}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 90:4-90:27
    Visibility: public -/
@[global_simps, irreducible]
def IoctlXfer.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 16#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::IoctlXfer}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 98:4-105:5
    Visibility: public -/
def IoctlXfer.Insts.Nv_rs_abiWire.encode
  (self : IoctlXfer) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes IoctlXfer.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.cmd)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.size)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 8#usize, «end» := 16#usize }
    let a2 ← lift (core.num.U64.to_le_bytes self.ptr)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    ok (core.result.Result.Ok (), bytes4)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::IoctlXfer}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 91:4-97:5
    Visibility: public -/
def IoctlXfer.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result IoctlXfer WireError)
  := do
  let r ← check bytes IoctlXfer.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let cmd ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let size ← lift (core.num.U32.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 16#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let ptr ← lift (core.num.U64.from_le_bytes a2)
    ok (core.result.Result.Ok { cmd, size, ptr })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      IoctlXfer (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::IoctlXfer}]
    Source: 'src/common/abi/src/lib.rs', lines 89:0-106:1 -/
@[reducible]
def IoctlXfer.Insts.Nv_rs_abiWire : Wire IoctlXfer := {
  SIZE := ok IoctlXfer.Insts.Nv_rs_abiWire.SIZE
  decode := IoctlXfer.Insts.Nv_rs_abiWire.decode
  encode := IoctlXfer.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::CardInfo]
    Source: 'src/common/abi/src/lib.rs', lines 109:0-120:1
    Visibility: public -/
structure CardInfo where
  valid : Std.U8
  pci_info : PciInfo
  gpu_id : Std.U32
  interrupt_line : Std.U16
  reg_address : Std.U64
  reg_size : Std.U64
  fb_address : Std.U64
  fb_size : Std.U64
  minor_number : Std.U32
  dev_name : Array Std.U8 10#usize

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::CardInfo}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 107:9-107:14
    Visibility: public -/
def CardInfo.Insts.CoreCloneClone.clone
  (self : CardInfo) : Result CardInfo := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::CardInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 107:9-107:14 -/
@[reducible]
def CardInfo.Insts.CoreCloneClone : core.clone.Clone CardInfo := {
  clone := CardInfo.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::CardInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 107:16-107:20 -/
@[reducible]
def CardInfo.Insts.CoreMarkerCopy : core.marker.Copy CardInfo := {
  cloneInst := CardInfo.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::CardInfo}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 107:22-107:27
    Visibility: public -/
def CardInfo.Insts.CoreFmtDebug.fmt
  (self : CardInfo) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU8 self.valid
  let dyn1 := Dyn.mk _ PciInfo.Insts.CoreFmtDebug self.pci_info
  let dyn2 := Dyn.mk _ core.fmt.DebugU32 self.gpu_id
  let dyn3 := Dyn.mk _ core.fmt.DebugU16 self.interrupt_line
  let dyn4 := Dyn.mk _ core.fmt.DebugU64 self.reg_address
  let dyn5 := Dyn.mk _ core.fmt.DebugU64 self.reg_size
  let dyn6 := Dyn.mk _ core.fmt.DebugU64 self.fb_address
  let dyn7 := Dyn.mk _ core.fmt.DebugU64 self.fb_size
  let dyn8 := Dyn.mk _ core.fmt.DebugU32 self.minor_number
  let dyn9 :=
    Dyn.mk _ (core.fmt.DebugShared (Array.Insts.CoreFmtDebug 10#usize
      core.fmt.DebugU8)) self.dev_name
  let s :=
    Array.to_slice
      (Array.make 10#usize [
        dyn, dyn1, dyn2, dyn3, dyn4, dyn5, dyn6, dyn7, dyn8, dyn9
        ])
  core.fmt.Formatter.debug_struct_fields_finish f (toStr
    "CardInfo valid pci_info gpu_id interrupt_line reg_address reg_size fb_address fb_size minor_number dev_name")
    s

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::CardInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 107:22-107:27 -/
@[reducible]
def CardInfo.Insts.CoreFmtDebug : core.fmt.Debug CardInfo := {
  fmt := CardInfo.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::CardInfo> for nv_rs_abi::CardInfo}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 107:29-107:38
    Visibility: public -/
def CardInfo.Insts.CoreCmpPartialEqCardInfo.eq
  (self : CardInfo) (other : CardInfo) : Result Bool := do
  if self.valid = other.valid
  then
    if self.gpu_id = other.gpu_id
    then
      if self.interrupt_line = other.interrupt_line
      then
        if self.reg_address = other.reg_address
        then
          if self.reg_size = other.reg_size
          then
            if self.fb_address = other.fb_address
            then
              if self.fb_size = other.fb_size
              then
                if self.minor_number = other.minor_number
                then
                  let b ←
                    PciInfo.Insts.CoreCmpPartialEqPciInfo.eq self.pci_info
                      other.pci_info
                  if b
                  then
                    core.array.equality.PartialEqArray.eq core.cmp.PartialEqU8
                      self.dev_name other.dev_name
                  else ok false
                else ok false
              else ok false
            else ok false
          else ok false
        else ok false
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::CardInfo> for nv_rs_abi::CardInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 107:29-107:38 -/
@[reducible]
def CardInfo.Insts.CoreCmpPartialEqCardInfo : core.cmp.PartialEq CardInfo
  CardInfo := {
  eq := CardInfo.Insts.CoreCmpPartialEqCardInfo.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::CardInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 107:29-107:38 -/
@[reducible]
def CardInfo.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq CardInfo := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::CardInfo}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 107:40-107:42
    Visibility: public -/
def CardInfo.Insts.CoreCmpEq.assert_fields_are_eq
  (self : CardInfo) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::CardInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 107:40-107:42 -/
@[reducible]
def CardInfo.Insts.CoreCmpEq : core.cmp.Eq CardInfo := {
  partialEqInst := CardInfo.Insts.CoreCmpPartialEqCardInfo
  assert_fields_are_eq := CardInfo.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::CardInfo}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 122:4-122:27
    Visibility: public -/
@[global_simps, irreducible]
def CardInfo.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 72#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::CardInfo}::encode]: loop body 0:
    Source: 'src/common/abi/src/lib.rs', lines 163:8-165:9
    Visibility: public -/
@[rust_loop_body]
def CardInfo.Insts.Nv_rs_abiWire.encode_loop.body
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter Std.U8))
  (bytes : Slice Std.U8) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.Iter Std.U8)) × (Slice Std.U8)) (Slice Std.U8))
  := do
  let (o, iter1) ←
    core.iter.adapters.enumerate.IteratorEnumerate.next
      (core.iter.traits.iterator.IteratorSliceIter Std.U8) iter
  match o with
  | none => ok (done bytes)
  | some p =>
    let (i, value) := p
    let i1 ← 60#usize + i
    let i2 ← i + 1#usize
    let i3 ← 60#usize + i2
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
        { start := i1, «end» := i3 }
    let a ← lift (core.num.U8.to_le_bytes value)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes1 := index_mut_back s2
    ok (cont (iter1, bytes1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::CardInfo}::encode]: loop 0:
    Source: 'src/common/abi/src/lib.rs', lines 163:8-165:9
    Visibility: public -/
@[rust_loop]
def CardInfo.Insts.Nv_rs_abiWire.encode_loop
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter Std.U8))
  (bytes : Slice Std.U8) :
  Result (Slice Std.U8)
  := do
  loop
    (fun (iter1, bytes1) => CardInfo.Insts.Nv_rs_abiWire.encode_loop.body iter1
      bytes1)
    (iter, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::CardInfo}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 151:4-167:5
    Visibility: public -/
def CardInfo.Insts.Nv_rs_abiWire.encode
  (self : CardInfo) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes CardInfo.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 1#usize }
    let a ← lift (core.num.U8.to_le_bytes self.valid)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 16#usize }
    let (r1, s4) ← PciInfo.Insts.Nv_rs_abiWire.encode self.pci_info s3
    let cf1 ← core.result.Result.Insts.CoreOpsTry.branch r1
    match cf1 with
    | core.ops.control_flow.ControlFlow.Continue _ =>
      let bytes3 := index_mut_back1 s4
      let (s5, index_mut_back2) ←
        core.slice.index.Slice.index_mut
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
          { start := 16#usize, «end» := 20#usize }
      let a1 ← lift (core.num.U32.to_le_bytes self.gpu_id)
      let s6 ← lift (Array.to_slice a1)
      let s7 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s5 s6
      let bytes4 := index_mut_back2 s7
      let (s8, index_mut_back3) ←
        core.slice.index.Slice.index_mut
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
          { start := 20#usize, «end» := 22#usize }
      let a2 ← lift (core.num.U16.to_le_bytes self.interrupt_line)
      let s9 ← lift (Array.to_slice a2)
      let s10 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s8 s9
      let bytes5 := index_mut_back3 s10
      let (s11, index_mut_back4) ←
        core.slice.index.Slice.index_mut
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes5
          { start := 24#usize, «end» := 32#usize }
      let a3 ← lift (core.num.U64.to_le_bytes self.reg_address)
      let s12 ← lift (Array.to_slice a3)
      let s13 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s11 s12
      let bytes6 := index_mut_back4 s13
      let (s14, index_mut_back5) ←
        core.slice.index.Slice.index_mut
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes6
          { start := 32#usize, «end» := 40#usize }
      let a4 ← lift (core.num.U64.to_le_bytes self.reg_size)
      let s15 ← lift (Array.to_slice a4)
      let s16 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s14 s15
      let bytes7 := index_mut_back5 s16
      let (s17, index_mut_back6) ←
        core.slice.index.Slice.index_mut
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes7
          { start := 40#usize, «end» := 48#usize }
      let a5 ← lift (core.num.U64.to_le_bytes self.fb_address)
      let s18 ← lift (Array.to_slice a5)
      let s19 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s17 s18
      let bytes8 := index_mut_back6 s19
      let (s20, index_mut_back7) ←
        core.slice.index.Slice.index_mut
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes8
          { start := 48#usize, «end» := 56#usize }
      let a6 ← lift (core.num.U64.to_le_bytes self.fb_size)
      let s21 ← lift (Array.to_slice a6)
      let s22 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s20 s21
      let bytes9 := index_mut_back7 s22
      let (s23, index_mut_back8) ←
        core.slice.index.Slice.index_mut
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes9
          { start := 56#usize, «end» := 60#usize }
      let a7 ← lift (core.num.U32.to_le_bytes self.minor_number)
      let s24 ← lift (Array.to_slice a7)
      let s25 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s23 s24
      let s26 ← lift (Array.to_slice self.dev_name)
      let i ← core.slice.Slice.iter s26
      let iter ←
        core.iter.traits.iterator.Iterator.enumerate.trait_default
          (core.iter.traits.iterator.IteratorSliceIter Std.U8) i
      let bytes10 := index_mut_back8 s25
      let bytes11 ← CardInfo.Insts.Nv_rs_abiWire.encode_loop iter bytes10
      ok (core.result.Result.Ok (), bytes11)
    | core.ops.control_flow.ControlFlow.Break residual =>
      let r2 ←
        core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
          Unit (core.convert.FromSame WireError) residual
      let bytes3 := index_mut_back1 s4
      ok (r2, bytes3)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::CardInfo}::decode]: loop body 0:
    Source: 'src/common/abi/src/lib.rs', lines 135:8-137:9
    Visibility: public -/
@[rust_loop_body]
def CardInfo.Insts.Nv_rs_abiWire.decode_loop.body
  (bytes : Slice Std.U8)
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8)) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U8)) ×
    (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut Std.U8)
    → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U8))) (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U8)))
  := do
  let (o, iter1, next_back) ←
    nextMut iter
  match o with
  | none => ok (done (let e := next_back iter1 none
                      back e))
  | some p =>
    let (i, _) := p
    let i1 ← 60#usize + i
    let i2 ← i + 1#usize
    let i3 ← 60#usize + i2
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := i1, «end» := i3 }
    let r ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r
    let value ← lift (core.num.U8.from_le_bytes a)
    ok (cont (iter1, fun e => let e1 := next_back e (some (i, value))
                              back e1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::CardInfo}::decode]: loop 0:
    Source: 'src/common/abi/src/lib.rs', lines 135:8-137:9
    Visibility: public -/
@[rust_loop]
def CardInfo.Insts.Nv_rs_abiWire.decode_loop
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8)) (bytes : Slice Std.U8) :
  Result (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U8))
  := do
  loop
    (fun (iter1, back1) => CardInfo.Insts.Nv_rs_abiWire.decode_loop.body bytes
      iter1 back1)
    (iter, back)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::CardInfo}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 123:4-150:5
    Visibility: public -/
def CardInfo.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) : Result (core.result.Result CardInfo WireError) := do
  let r ← check bytes CardInfo.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 1#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let valid ← lift (core.num.U8.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 16#usize }
    let r2 ← PciInfo.Insts.Nv_rs_abiWire.decode s1
    let cf1 ← core.result.Result.Insts.CoreOpsTry.branch r2
    match cf1 with
    | core.ops.control_flow.ControlFlow.Continue val =>
      let s2 ←
        core.slice.index.Slice.index
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
          { start := 16#usize, «end» := 20#usize }
      let r3 ←
        core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s2
      let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
      let gpu_id ← lift (core.num.U32.from_le_bytes a1)
      let s3 ←
        core.slice.index.Slice.index
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
          { start := 20#usize, «end» := 22#usize }
      let r4 ←
        core.array.TryFromArrayCopySlice.try_from 2#usize core.marker.CopyU8 s3
      let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
      let interrupt_line ← lift (core.num.U16.from_le_bytes a2)
      let s4 ←
        core.slice.index.Slice.index
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
          { start := 24#usize, «end» := 32#usize }
      let r5 ←
        core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s4
      let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r5
      let reg_address ← lift (core.num.U64.from_le_bytes a3)
      let s5 ←
        core.slice.index.Slice.index
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
          { start := 32#usize, «end» := 40#usize }
      let r6 ←
        core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s5
      let a4 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r6
      let reg_size ← lift (core.num.U64.from_le_bytes a4)
      let s6 ←
        core.slice.index.Slice.index
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
          { start := 40#usize, «end» := 48#usize }
      let r7 ←
        core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s6
      let a5 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r7
      let fb_address ← lift (core.num.U64.from_le_bytes a5)
      let s7 ←
        core.slice.index.Slice.index
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
          { start := 48#usize, «end» := 56#usize }
      let r8 ←
        core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s7
      let a6 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r8
      let fb_size ← lift (core.num.U64.from_le_bytes a6)
      let s8 ←
        core.slice.index.Slice.index
          (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
          { start := 56#usize, «end» := 60#usize }
      let r9 ←
        core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s8
      let a7 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r9
      let minor_number ← lift (core.num.U32.from_le_bytes a7)
      let dev_name := Array.repeat 10#usize 0#u8
      let (s9, to_slice_mut_back) ← lift (Array.to_slice_mut dev_name)
      let (im, iter_mut_back) ← core.slice.Slice.iter_mut s9
      let (iter, trait_default_back) ←
        enumerateMut im
      let back ←
        CardInfo.Insts.Nv_rs_abiWire.decode_loop iter (fun e => e) bytes
      let im1 := trait_default_back back
      let s10 := iter_mut_back im1
      let dev_name1 := to_slice_mut_back s10
      ok (core.result.Result.Ok
        {
          valid,
          pci_info := val,
          gpu_id,
          interrupt_line,
          reg_address,
          reg_size,
          fb_address,
          fb_size,
          minor_number,
          dev_name := dev_name1
        })
    | core.ops.control_flow.ControlFlow.Break residual =>
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        CardInfo (core.convert.FromSame WireError) residual
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      CardInfo (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::CardInfo}]
    Source: 'src/common/abi/src/lib.rs', lines 121:0-168:1 -/
@[reducible]
def CardInfo.Insts.Nv_rs_abiWire : Wire CardInfo := {
  SIZE := ok CardInfo.Insts.Nv_rs_abiWire.SIZE
  decode := CardInfo.Insts.Nv_rs_abiWire.decode
  encode := CardInfo.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::AllocOsEvent]
    Source: 'src/common/abi/src/lib.rs', lines 171:0-176:1
    Visibility: public -/
structure AllocOsEvent where
  h_client : Std.U32
  h_device : Std.U32
  fd : Std.U32
  status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::AllocOsEvent}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 169:9-169:14
    Visibility: public -/
def AllocOsEvent.Insts.CoreCloneClone.clone
  (self : AllocOsEvent) : Result AllocOsEvent := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::AllocOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 169:9-169:14 -/
@[reducible]
def AllocOsEvent.Insts.CoreCloneClone : core.clone.Clone AllocOsEvent := {
  clone := AllocOsEvent.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::AllocOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 169:16-169:20 -/
@[reducible]
def AllocOsEvent.Insts.CoreMarkerCopy : core.marker.Copy AllocOsEvent := {
  cloneInst := AllocOsEvent.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::AllocOsEvent}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 169:22-169:27
    Visibility: public -/
def AllocOsEvent.Insts.CoreFmtDebug.fmt
  (self : AllocOsEvent) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.h_client
  let dyn1 := Dyn.mk _ core.fmt.DebugU32 self.h_device
  let dyn2 := Dyn.mk _ core.fmt.DebugU32 self.fd
  let dyn3 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.status
  core.fmt.Formatter.debug_struct_field4_finish f (toStr
    "AllocOsEvent h_client h_device fd status") dyn dyn1 dyn2 dyn3

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::AllocOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 169:22-169:27 -/
@[reducible]
def AllocOsEvent.Insts.CoreFmtDebug : core.fmt.Debug AllocOsEvent := {
  fmt := AllocOsEvent.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::AllocOsEvent> for nv_rs_abi::AllocOsEvent}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 169:29-169:38
    Visibility: public -/
def AllocOsEvent.Insts.CoreCmpPartialEqAllocOsEvent.eq
  (self : AllocOsEvent) (other : AllocOsEvent) : Result Bool := do
  if self.h_client = other.h_client
  then
    if self.h_device = other.h_device
    then
      if self.fd = other.fd
      then ok (self.status = other.status)
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::AllocOsEvent> for nv_rs_abi::AllocOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 169:29-169:38 -/
@[reducible]
def AllocOsEvent.Insts.CoreCmpPartialEqAllocOsEvent : core.cmp.PartialEq
  AllocOsEvent AllocOsEvent := {
  eq := AllocOsEvent.Insts.CoreCmpPartialEqAllocOsEvent.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::AllocOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 169:29-169:38 -/
@[reducible]
def AllocOsEvent.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq AllocOsEvent := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::AllocOsEvent}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 169:40-169:42
    Visibility: public -/
def AllocOsEvent.Insts.CoreCmpEq.assert_fields_are_eq
  (self : AllocOsEvent) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::AllocOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 169:40-169:42 -/
@[reducible]
def AllocOsEvent.Insts.CoreCmpEq : core.cmp.Eq AllocOsEvent := {
  partialEqInst := AllocOsEvent.Insts.CoreCmpPartialEqAllocOsEvent
  assert_fields_are_eq := AllocOsEvent.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::AllocOsEvent}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 178:4-178:27
    Visibility: public -/
@[global_simps, irreducible]
def AllocOsEvent.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 16#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::AllocOsEvent}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 192:4-200:5
    Visibility: public -/
def AllocOsEvent.Insts.Nv_rs_abiWire.encode
  (self : AllocOsEvent) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes AllocOsEvent.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.h_client)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.h_device)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 8#usize, «end» := 12#usize }
    let a2 ← lift (core.num.U32.to_le_bytes self.fd)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    let (s9, index_mut_back3) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
        { start := 12#usize, «end» := 16#usize }
    let a3 ← lift (core.num.U32.to_le_bytes self.status)
    let s10 ← lift (Array.to_slice a3)
    let s11 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s9 s10
    let bytes5 := index_mut_back3 s11
    ok (core.result.Result.Ok (), bytes5)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::AllocOsEvent}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 179:4-191:5
    Visibility: public -/
def AllocOsEvent.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result AllocOsEvent WireError)
  := do
  let r ← check bytes AllocOsEvent.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let h_client ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let h_device ← lift (core.num.U32.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 12#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let fd ← lift (core.num.U32.from_le_bytes a2)
    let s3 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 12#usize, «end» := 16#usize }
    let r4 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s3
    let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
    let status ← lift (core.num.U32.from_le_bytes a3)
    ok (core.result.Result.Ok { h_client, h_device, fd, status })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      AllocOsEvent (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::AllocOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 177:0-201:1 -/
@[reducible]
def AllocOsEvent.Insts.Nv_rs_abiWire : Wire AllocOsEvent := {
  SIZE := ok AllocOsEvent.Insts.Nv_rs_abiWire.SIZE
  decode := AllocOsEvent.Insts.Nv_rs_abiWire.decode
  encode := AllocOsEvent.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::FreeOsEvent]
    Source: 'src/common/abi/src/lib.rs', lines 204:0-209:1
    Visibility: public -/
structure FreeOsEvent where
  h_client : Std.U32
  h_device : Std.U32
  fd : Std.U32
  status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::FreeOsEvent}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 202:9-202:14
    Visibility: public -/
def FreeOsEvent.Insts.CoreCloneClone.clone
  (self : FreeOsEvent) : Result FreeOsEvent := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::FreeOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 202:9-202:14 -/
@[reducible]
def FreeOsEvent.Insts.CoreCloneClone : core.clone.Clone FreeOsEvent := {
  clone := FreeOsEvent.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::FreeOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 202:16-202:20 -/
@[reducible]
def FreeOsEvent.Insts.CoreMarkerCopy : core.marker.Copy FreeOsEvent := {
  cloneInst := FreeOsEvent.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::FreeOsEvent}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 202:22-202:27
    Visibility: public -/
def FreeOsEvent.Insts.CoreFmtDebug.fmt
  (self : FreeOsEvent) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.h_client
  let dyn1 := Dyn.mk _ core.fmt.DebugU32 self.h_device
  let dyn2 := Dyn.mk _ core.fmt.DebugU32 self.fd
  let dyn3 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.status
  core.fmt.Formatter.debug_struct_field4_finish f (toStr
    "FreeOsEvent h_client h_device fd status") dyn dyn1 dyn2 dyn3

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::FreeOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 202:22-202:27 -/
@[reducible]
def FreeOsEvent.Insts.CoreFmtDebug : core.fmt.Debug FreeOsEvent := {
  fmt := FreeOsEvent.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::FreeOsEvent> for nv_rs_abi::FreeOsEvent}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 202:29-202:38
    Visibility: public -/
def FreeOsEvent.Insts.CoreCmpPartialEqFreeOsEvent.eq
  (self : FreeOsEvent) (other : FreeOsEvent) : Result Bool := do
  if self.h_client = other.h_client
  then
    if self.h_device = other.h_device
    then
      if self.fd = other.fd
      then ok (self.status = other.status)
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::FreeOsEvent> for nv_rs_abi::FreeOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 202:29-202:38 -/
@[reducible]
def FreeOsEvent.Insts.CoreCmpPartialEqFreeOsEvent : core.cmp.PartialEq
  FreeOsEvent FreeOsEvent := {
  eq := FreeOsEvent.Insts.CoreCmpPartialEqFreeOsEvent.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::FreeOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 202:29-202:38 -/
@[reducible]
def FreeOsEvent.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq FreeOsEvent := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::FreeOsEvent}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 202:40-202:42
    Visibility: public -/
def FreeOsEvent.Insts.CoreCmpEq.assert_fields_are_eq
  (self : FreeOsEvent) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::FreeOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 202:40-202:42 -/
@[reducible]
def FreeOsEvent.Insts.CoreCmpEq : core.cmp.Eq FreeOsEvent := {
  partialEqInst := FreeOsEvent.Insts.CoreCmpPartialEqFreeOsEvent
  assert_fields_are_eq := FreeOsEvent.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::FreeOsEvent}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 211:4-211:27
    Visibility: public -/
@[global_simps, irreducible]
def FreeOsEvent.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 16#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::FreeOsEvent}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 225:4-233:5
    Visibility: public -/
def FreeOsEvent.Insts.Nv_rs_abiWire.encode
  (self : FreeOsEvent) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes FreeOsEvent.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.h_client)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.h_device)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 8#usize, «end» := 12#usize }
    let a2 ← lift (core.num.U32.to_le_bytes self.fd)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    let (s9, index_mut_back3) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
        { start := 12#usize, «end» := 16#usize }
    let a3 ← lift (core.num.U32.to_le_bytes self.status)
    let s10 ← lift (Array.to_slice a3)
    let s11 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s9 s10
    let bytes5 := index_mut_back3 s11
    ok (core.result.Result.Ok (), bytes5)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::FreeOsEvent}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 212:4-224:5
    Visibility: public -/
def FreeOsEvent.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result FreeOsEvent WireError)
  := do
  let r ← check bytes FreeOsEvent.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let h_client ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let h_device ← lift (core.num.U32.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 12#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let fd ← lift (core.num.U32.from_le_bytes a2)
    let s3 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 12#usize, «end» := 16#usize }
    let r4 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s3
    let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
    let status ← lift (core.num.U32.from_le_bytes a3)
    ok (core.result.Result.Ok { h_client, h_device, fd, status })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      FreeOsEvent (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::FreeOsEvent}]
    Source: 'src/common/abi/src/lib.rs', lines 210:0-234:1 -/
@[reducible]
def FreeOsEvent.Insts.Nv_rs_abiWire : Wire FreeOsEvent := {
  SIZE := ok FreeOsEvent.Insts.Nv_rs_abiWire.SIZE
  decode := FreeOsEvent.Insts.Nv_rs_abiWire.decode
  encode := FreeOsEvent.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::StatusCode]
    Source: 'src/common/abi/src/lib.rs', lines 237:0-242:1
    Visibility: public -/
structure StatusCode where
  domain : Std.U32
  bus : Std.U8
  slot : Std.U8
  status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::StatusCode}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 235:9-235:14
    Visibility: public -/
def StatusCode.Insts.CoreCloneClone.clone
  (self : StatusCode) : Result StatusCode := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::StatusCode}]
    Source: 'src/common/abi/src/lib.rs', lines 235:9-235:14 -/
@[reducible]
def StatusCode.Insts.CoreCloneClone : core.clone.Clone StatusCode := {
  clone := StatusCode.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::StatusCode}]
    Source: 'src/common/abi/src/lib.rs', lines 235:16-235:20 -/
@[reducible]
def StatusCode.Insts.CoreMarkerCopy : core.marker.Copy StatusCode := {
  cloneInst := StatusCode.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::StatusCode}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 235:22-235:27
    Visibility: public -/
def StatusCode.Insts.CoreFmtDebug.fmt
  (self : StatusCode) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.domain
  let dyn1 := Dyn.mk _ core.fmt.DebugU8 self.bus
  let dyn2 := Dyn.mk _ core.fmt.DebugU8 self.slot
  let dyn3 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.status
  core.fmt.Formatter.debug_struct_field4_finish f (toStr
    "StatusCode domain bus slot status") dyn dyn1 dyn2 dyn3

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::StatusCode}]
    Source: 'src/common/abi/src/lib.rs', lines 235:22-235:27 -/
@[reducible]
def StatusCode.Insts.CoreFmtDebug : core.fmt.Debug StatusCode := {
  fmt := StatusCode.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::StatusCode> for nv_rs_abi::StatusCode}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 235:29-235:38
    Visibility: public -/
def StatusCode.Insts.CoreCmpPartialEqStatusCode.eq
  (self : StatusCode) (other : StatusCode) : Result Bool := do
  if self.domain = other.domain
  then
    if self.bus = other.bus
    then
      if self.slot = other.slot
      then ok (self.status = other.status)
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::StatusCode> for nv_rs_abi::StatusCode}]
    Source: 'src/common/abi/src/lib.rs', lines 235:29-235:38 -/
@[reducible]
def StatusCode.Insts.CoreCmpPartialEqStatusCode : core.cmp.PartialEq StatusCode
  StatusCode := {
  eq := StatusCode.Insts.CoreCmpPartialEqStatusCode.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::StatusCode}]
    Source: 'src/common/abi/src/lib.rs', lines 235:29-235:38 -/
@[reducible]
def StatusCode.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq StatusCode := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::StatusCode}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 235:40-235:42
    Visibility: public -/
def StatusCode.Insts.CoreCmpEq.assert_fields_are_eq
  (self : StatusCode) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::StatusCode}]
    Source: 'src/common/abi/src/lib.rs', lines 235:40-235:42 -/
@[reducible]
def StatusCode.Insts.CoreCmpEq : core.cmp.Eq StatusCode := {
  partialEqInst := StatusCode.Insts.CoreCmpPartialEqStatusCode
  assert_fields_are_eq := StatusCode.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::StatusCode}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 244:4-244:27
    Visibility: public -/
@[global_simps, irreducible]
def StatusCode.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 12#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::StatusCode}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 258:4-266:5
    Visibility: public -/
def StatusCode.Insts.Nv_rs_abiWire.encode
  (self : StatusCode) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes StatusCode.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.domain)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 5#usize }
    let a1 ← lift (core.num.U8.to_le_bytes self.bus)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 5#usize, «end» := 6#usize }
    let a2 ← lift (core.num.U8.to_le_bytes self.slot)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    let (s9, index_mut_back3) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
        { start := 8#usize, «end» := 12#usize }
    let a3 ← lift (core.num.U32.to_le_bytes self.status)
    let s10 ← lift (Array.to_slice a3)
    let s11 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s9 s10
    let bytes5 := index_mut_back3 s11
    ok (core.result.Result.Ok (), bytes5)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::StatusCode}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 245:4-257:5
    Visibility: public -/
def StatusCode.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result StatusCode WireError)
  := do
  let r ← check bytes StatusCode.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let domain ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 5#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let bus ← lift (core.num.U8.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 5#usize, «end» := 6#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let slot ← lift (core.num.U8.from_le_bytes a2)
    let s3 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 12#usize }
    let r4 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s3
    let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
    let status ← lift (core.num.U32.from_le_bytes a3)
    ok (core.result.Result.Ok { domain, bus, slot, status })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      StatusCode (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::StatusCode}]
    Source: 'src/common/abi/src/lib.rs', lines 243:0-267:1 -/
@[reducible]
def StatusCode.Insts.Nv_rs_abiWire : Wire StatusCode := {
  SIZE := ok StatusCode.Insts.Nv_rs_abiWire.SIZE
  decode := StatusCode.Insts.Nv_rs_abiWire.decode
  encode := StatusCode.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::RmApiVersion]
    Source: 'src/common/abi/src/lib.rs', lines 270:0-274:1
    Visibility: public -/
structure RmApiVersion where
  cmd : Std.U32
  reply : Std.U32
  version_string : Array Std.U8 64#usize

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RmApiVersion}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 268:9-268:14
    Visibility: public -/
def RmApiVersion.Insts.CoreCloneClone.clone
  (self : RmApiVersion) : Result RmApiVersion := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RmApiVersion}]
    Source: 'src/common/abi/src/lib.rs', lines 268:9-268:14 -/
@[reducible]
def RmApiVersion.Insts.CoreCloneClone : core.clone.Clone RmApiVersion := {
  clone := RmApiVersion.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::RmApiVersion}]
    Source: 'src/common/abi/src/lib.rs', lines 268:16-268:20 -/
@[reducible]
def RmApiVersion.Insts.CoreMarkerCopy : core.marker.Copy RmApiVersion := {
  cloneInst := RmApiVersion.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RmApiVersion}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 268:22-268:27
    Visibility: public -/
def RmApiVersion.Insts.CoreFmtDebug.fmt
  (self : RmApiVersion) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.cmd
  let dyn1 := Dyn.mk _ core.fmt.DebugU32 self.reply
  let dyn2 :=
    Dyn.mk _ (core.fmt.DebugShared (Array.Insts.CoreFmtDebug 64#usize
      core.fmt.DebugU8)) self.version_string
  core.fmt.Formatter.debug_struct_field3_finish f (toStr
    "RmApiVersion cmd reply version_string") dyn dyn1 dyn2

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RmApiVersion}]
    Source: 'src/common/abi/src/lib.rs', lines 268:22-268:27 -/
@[reducible]
def RmApiVersion.Insts.CoreFmtDebug : core.fmt.Debug RmApiVersion := {
  fmt := RmApiVersion.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RmApiVersion> for nv_rs_abi::RmApiVersion}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 268:29-268:38
    Visibility: public -/
def RmApiVersion.Insts.CoreCmpPartialEqRmApiVersion.eq
  (self : RmApiVersion) (other : RmApiVersion) : Result Bool := do
  if self.cmd = other.cmd
  then
    if self.reply = other.reply
    then
      core.array.equality.PartialEqArray.eq core.cmp.PartialEqU8
        self.version_string other.version_string
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RmApiVersion> for nv_rs_abi::RmApiVersion}]
    Source: 'src/common/abi/src/lib.rs', lines 268:29-268:38 -/
@[reducible]
def RmApiVersion.Insts.CoreCmpPartialEqRmApiVersion : core.cmp.PartialEq
  RmApiVersion RmApiVersion := {
  eq := RmApiVersion.Insts.CoreCmpPartialEqRmApiVersion.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::RmApiVersion}]
    Source: 'src/common/abi/src/lib.rs', lines 268:29-268:38 -/
@[reducible]
def RmApiVersion.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq RmApiVersion := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RmApiVersion}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 268:40-268:42
    Visibility: public -/
def RmApiVersion.Insts.CoreCmpEq.assert_fields_are_eq
  (self : RmApiVersion) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RmApiVersion}]
    Source: 'src/common/abi/src/lib.rs', lines 268:40-268:42 -/
@[reducible]
def RmApiVersion.Insts.CoreCmpEq : core.cmp.Eq RmApiVersion := {
  partialEqInst := RmApiVersion.Insts.CoreCmpPartialEqRmApiVersion
  assert_fields_are_eq := RmApiVersion.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmApiVersion}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 276:4-276:27
    Visibility: public -/
@[global_simps, irreducible]
def RmApiVersion.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 72#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmApiVersion}::encode]: loop body 0:
    Source: 'src/common/abi/src/lib.rs', lines 296:8-298:9
    Visibility: public -/
@[rust_loop_body]
def RmApiVersion.Insts.Nv_rs_abiWire.encode_loop.body
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter Std.U8))
  (bytes : Slice Std.U8) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.Iter Std.U8)) × (Slice Std.U8)) (Slice Std.U8))
  := do
  let (o, iter1) ←
    core.iter.adapters.enumerate.IteratorEnumerate.next
      (core.iter.traits.iterator.IteratorSliceIter Std.U8) iter
  match o with
  | none => ok (done bytes)
  | some p =>
    let (i, value) := p
    let i1 ← 8#usize + i
    let i2 ← i + 1#usize
    let i3 ← 8#usize + i2
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
        { start := i1, «end» := i3 }
    let a ← lift (core.num.U8.to_le_bytes value)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes1 := index_mut_back s2
    ok (cont (iter1, bytes1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmApiVersion}::encode]: loop 0:
    Source: 'src/common/abi/src/lib.rs', lines 296:8-298:9
    Visibility: public -/
@[rust_loop]
def RmApiVersion.Insts.Nv_rs_abiWire.encode_loop
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter Std.U8))
  (bytes : Slice Std.U8) :
  Result (Slice Std.U8)
  := do
  loop
    (fun (iter1, bytes1) => RmApiVersion.Insts.Nv_rs_abiWire.encode_loop.body
      iter1 bytes1)
    (iter, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmApiVersion}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 291:4-300:5
    Visibility: public -/
def RmApiVersion.Insts.Nv_rs_abiWire.encode
  (self : RmApiVersion) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes RmApiVersion.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.cmd)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.reply)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let s6 ← lift (Array.to_slice self.version_string)
    let i ← core.slice.Slice.iter s6
    let iter ←
      core.iter.traits.iterator.Iterator.enumerate.trait_default
        (core.iter.traits.iterator.IteratorSliceIter Std.U8) i
    let bytes3 := index_mut_back1 s5
    let bytes4 ← RmApiVersion.Insts.Nv_rs_abiWire.encode_loop iter bytes3
    ok (core.result.Result.Ok (), bytes4)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmApiVersion}::decode]: loop body 0:
    Source: 'src/common/abi/src/lib.rs', lines 282:8-284:9
    Visibility: public -/
@[rust_loop_body]
def RmApiVersion.Insts.Nv_rs_abiWire.decode_loop.body
  (bytes : Slice Std.U8)
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8)) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U8)) ×
    (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut Std.U8)
    → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U8))) (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U8)))
  := do
  let (o, iter1, next_back) ←
    nextMut iter
  match o with
  | none => ok (done (let e := next_back iter1 none
                      back e))
  | some p =>
    let (i, _) := p
    let i1 ← 8#usize + i
    let i2 ← i + 1#usize
    let i3 ← 8#usize + i2
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := i1, «end» := i3 }
    let r ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r
    let value ← lift (core.num.U8.from_le_bytes a)
    ok (cont (iter1, fun e => let e1 := next_back e (some (i, value))
                              back e1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmApiVersion}::decode]: loop 0:
    Source: 'src/common/abi/src/lib.rs', lines 282:8-284:9
    Visibility: public -/
@[rust_loop]
def RmApiVersion.Insts.Nv_rs_abiWire.decode_loop
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U8)) (bytes : Slice Std.U8) :
  Result (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U8))
  := do
  loop
    (fun (iter1, back1) => RmApiVersion.Insts.Nv_rs_abiWire.decode_loop.body
      bytes iter1 back1)
    (iter, back)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmApiVersion}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 277:4-290:5
    Visibility: public -/
def RmApiVersion.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result RmApiVersion WireError)
  := do
  let r ← check bytes RmApiVersion.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let cmd ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let reply ← lift (core.num.U32.from_le_bytes a1)
    let version_string := Array.repeat 64#usize 0#u8
    let (s2, to_slice_mut_back) ← lift (Array.to_slice_mut version_string)
    let (im, iter_mut_back) ← core.slice.Slice.iter_mut s2
    let (iter, trait_default_back) ←
      enumerateMut im
    let back ←
      RmApiVersion.Insts.Nv_rs_abiWire.decode_loop iter (fun e => e) bytes
    let im1 := trait_default_back back
    let s3 := iter_mut_back im1
    let version_string1 := to_slice_mut_back s3
    ok (core.result.Result.Ok
      { cmd, reply, version_string := version_string1 })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      RmApiVersion (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmApiVersion}]
    Source: 'src/common/abi/src/lib.rs', lines 275:0-301:1 -/
@[reducible]
def RmApiVersion.Insts.Nv_rs_abiWire : Wire RmApiVersion := {
  SIZE := ok RmApiVersion.Insts.Nv_rs_abiWire.SIZE
  decode := RmApiVersion.Insts.Nv_rs_abiWire.decode
  encode := RmApiVersion.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::QueryDeviceIntr]
    Source: 'src/common/abi/src/lib.rs', lines 304:0-307:1
    Visibility: public -/
structure QueryDeviceIntr where
  intr_status : Std.U32
  status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::QueryDeviceIntr}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 302:9-302:14
    Visibility: public -/
def QueryDeviceIntr.Insts.CoreCloneClone.clone
  (self : QueryDeviceIntr) : Result QueryDeviceIntr := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::QueryDeviceIntr}]
    Source: 'src/common/abi/src/lib.rs', lines 302:9-302:14 -/
@[reducible]
def QueryDeviceIntr.Insts.CoreCloneClone : core.clone.Clone QueryDeviceIntr
  := {
  clone := QueryDeviceIntr.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::QueryDeviceIntr}]
    Source: 'src/common/abi/src/lib.rs', lines 302:16-302:20 -/
@[reducible]
def QueryDeviceIntr.Insts.CoreMarkerCopy : core.marker.Copy QueryDeviceIntr
  := {
  cloneInst := QueryDeviceIntr.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::QueryDeviceIntr}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 302:22-302:27
    Visibility: public -/
def QueryDeviceIntr.Insts.CoreFmtDebug.fmt
  (self : QueryDeviceIntr) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.intr_status
  let dyn1 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.status
  core.fmt.Formatter.debug_struct_field2_finish f (toStr
    "QueryDeviceIntr intr_status status") dyn dyn1

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::QueryDeviceIntr}]
    Source: 'src/common/abi/src/lib.rs', lines 302:22-302:27 -/
@[reducible]
def QueryDeviceIntr.Insts.CoreFmtDebug : core.fmt.Debug QueryDeviceIntr := {
  fmt := QueryDeviceIntr.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::QueryDeviceIntr> for nv_rs_abi::QueryDeviceIntr}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 302:29-302:38
    Visibility: public -/
def QueryDeviceIntr.Insts.CoreCmpPartialEqQueryDeviceIntr.eq
  (self : QueryDeviceIntr) (other : QueryDeviceIntr) : Result Bool := do
  if self.intr_status = other.intr_status
  then ok (self.status = other.status)
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::QueryDeviceIntr> for nv_rs_abi::QueryDeviceIntr}]
    Source: 'src/common/abi/src/lib.rs', lines 302:29-302:38 -/
@[reducible]
def QueryDeviceIntr.Insts.CoreCmpPartialEqQueryDeviceIntr : core.cmp.PartialEq
  QueryDeviceIntr QueryDeviceIntr := {
  eq := QueryDeviceIntr.Insts.CoreCmpPartialEqQueryDeviceIntr.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::QueryDeviceIntr}]
    Source: 'src/common/abi/src/lib.rs', lines 302:29-302:38 -/
@[reducible]
def QueryDeviceIntr.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq QueryDeviceIntr := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::QueryDeviceIntr}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 302:40-302:42
    Visibility: public -/
def QueryDeviceIntr.Insts.CoreCmpEq.assert_fields_are_eq
  (self : QueryDeviceIntr) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::QueryDeviceIntr}]
    Source: 'src/common/abi/src/lib.rs', lines 302:40-302:42 -/
@[reducible]
def QueryDeviceIntr.Insts.CoreCmpEq : core.cmp.Eq QueryDeviceIntr := {
  partialEqInst := QueryDeviceIntr.Insts.CoreCmpPartialEqQueryDeviceIntr
  assert_fields_are_eq := QueryDeviceIntr.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::QueryDeviceIntr}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 309:4-309:26
    Visibility: public -/
@[global_simps, irreducible]
def QueryDeviceIntr.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 8#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::QueryDeviceIntr}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 319:4-325:5
    Visibility: public -/
def QueryDeviceIntr.Insts.Nv_rs_abiWire.encode
  (self : QueryDeviceIntr) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes QueryDeviceIntr.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.intr_status)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.status)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    ok (core.result.Result.Ok (), bytes3)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::QueryDeviceIntr}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 310:4-318:5
    Visibility: public -/
def QueryDeviceIntr.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result QueryDeviceIntr WireError)
  := do
  let r ← check bytes QueryDeviceIntr.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let intr_status ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let status ← lift (core.num.U32.from_le_bytes a1)
    ok (core.result.Result.Ok { intr_status, status })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      QueryDeviceIntr (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::QueryDeviceIntr}]
    Source: 'src/common/abi/src/lib.rs', lines 308:0-326:1 -/
@[reducible]
def QueryDeviceIntr.Insts.Nv_rs_abiWire : Wire QueryDeviceIntr := {
  SIZE := ok QueryDeviceIntr.Insts.Nv_rs_abiWire.SIZE
  decode := QueryDeviceIntr.Insts.Nv_rs_abiWire.decode
  encode := QueryDeviceIntr.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::SysParams]
    Source: 'src/common/abi/src/lib.rs', lines 329:0-331:1
    Visibility: public -/
structure SysParams where
  memblock_size : Std.U64

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::SysParams}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 327:9-327:14
    Visibility: public -/
def SysParams.Insts.CoreCloneClone.clone
  (self : SysParams) : Result SysParams := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::SysParams}]
    Source: 'src/common/abi/src/lib.rs', lines 327:9-327:14 -/
@[reducible]
def SysParams.Insts.CoreCloneClone : core.clone.Clone SysParams := {
  clone := SysParams.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::SysParams}]
    Source: 'src/common/abi/src/lib.rs', lines 327:16-327:20 -/
@[reducible]
def SysParams.Insts.CoreMarkerCopy : core.marker.Copy SysParams := {
  cloneInst := SysParams.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::SysParams}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 327:22-327:27
    Visibility: public -/
def SysParams.Insts.CoreFmtDebug.fmt
  (self : SysParams) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn :=
    Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU64) self.memblock_size
  core.fmt.Formatter.debug_struct_field1_finish f (toStr
    "SysParams memblock_size") dyn

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::SysParams}]
    Source: 'src/common/abi/src/lib.rs', lines 327:22-327:27 -/
@[reducible]
def SysParams.Insts.CoreFmtDebug : core.fmt.Debug SysParams := {
  fmt := SysParams.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::SysParams> for nv_rs_abi::SysParams}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 327:29-327:38
    Visibility: public -/
def SysParams.Insts.CoreCmpPartialEqSysParams.eq
  (self : SysParams) (other : SysParams) : Result Bool := do
  ok (self.memblock_size = other.memblock_size)

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::SysParams> for nv_rs_abi::SysParams}]
    Source: 'src/common/abi/src/lib.rs', lines 327:29-327:38 -/
@[reducible]
def SysParams.Insts.CoreCmpPartialEqSysParams : core.cmp.PartialEq SysParams
  SysParams := {
  eq := SysParams.Insts.CoreCmpPartialEqSysParams.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::SysParams}]
    Source: 'src/common/abi/src/lib.rs', lines 327:29-327:38 -/
@[reducible]
def SysParams.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq SysParams := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::SysParams}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 327:40-327:42
    Visibility: public -/
def SysParams.Insts.CoreCmpEq.assert_fields_are_eq
  (self : SysParams) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::SysParams}]
    Source: 'src/common/abi/src/lib.rs', lines 327:40-327:42 -/
@[reducible]
def SysParams.Insts.CoreCmpEq : core.cmp.Eq SysParams := {
  partialEqInst := SysParams.Insts.CoreCmpPartialEqSysParams
  assert_fields_are_eq := SysParams.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::SysParams}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 333:4-333:26
    Visibility: public -/
@[global_simps, irreducible]
def SysParams.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 8#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::SysParams}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 339:4-344:5
    Visibility: public -/
def SysParams.Insts.Nv_rs_abiWire.encode
  (self : SysParams) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes SysParams.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 8#usize }
    let a ← lift (core.num.U64.to_le_bytes self.memblock_size)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    ok (core.result.Result.Ok (), bytes2)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::SysParams}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 334:4-338:5
    Visibility: public -/
def SysParams.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result SysParams WireError)
  := do
  let r ← check bytes SysParams.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 8#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let memblock_size ← lift (core.num.U64.from_le_bytes a)
    ok (core.result.Result.Ok { memblock_size })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      SysParams (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::SysParams}]
    Source: 'src/common/abi/src/lib.rs', lines 332:0-345:1 -/
@[reducible]
def SysParams.Insts.Nv_rs_abiWire : Wire SysParams := {
  SIZE := ok SysParams.Insts.Nv_rs_abiWire.SIZE
  decode := SysParams.Insts.Nv_rs_abiWire.decode
  encode := SysParams.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::RegisterFd]
    Source: 'src/common/abi/src/lib.rs', lines 348:0-350:1
    Visibility: public -/
structure RegisterFd where
  ctl_fd : Std.I32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RegisterFd}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 346:9-346:14
    Visibility: public -/
def RegisterFd.Insts.CoreCloneClone.clone
  (self : RegisterFd) : Result RegisterFd := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RegisterFd}]
    Source: 'src/common/abi/src/lib.rs', lines 346:9-346:14 -/
@[reducible]
def RegisterFd.Insts.CoreCloneClone : core.clone.Clone RegisterFd := {
  clone := RegisterFd.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::RegisterFd}]
    Source: 'src/common/abi/src/lib.rs', lines 346:16-346:20 -/
@[reducible]
def RegisterFd.Insts.CoreMarkerCopy : core.marker.Copy RegisterFd := {
  cloneInst := RegisterFd.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RegisterFd}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 346:22-346:27
    Visibility: public -/
def RegisterFd.Insts.CoreFmtDebug.fmt
  (self : RegisterFd) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugI32) self.ctl_fd
  core.fmt.Formatter.debug_struct_field1_finish f (toStr "RegisterFd ctl_fd")
    dyn

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RegisterFd}]
    Source: 'src/common/abi/src/lib.rs', lines 346:22-346:27 -/
@[reducible]
def RegisterFd.Insts.CoreFmtDebug : core.fmt.Debug RegisterFd := {
  fmt := RegisterFd.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RegisterFd> for nv_rs_abi::RegisterFd}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 346:29-346:38
    Visibility: public -/
def RegisterFd.Insts.CoreCmpPartialEqRegisterFd.eq
  (self : RegisterFd) (other : RegisterFd) : Result Bool := do
  ok (self.ctl_fd = other.ctl_fd)

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RegisterFd> for nv_rs_abi::RegisterFd}]
    Source: 'src/common/abi/src/lib.rs', lines 346:29-346:38 -/
@[reducible]
def RegisterFd.Insts.CoreCmpPartialEqRegisterFd : core.cmp.PartialEq RegisterFd
  RegisterFd := {
  eq := RegisterFd.Insts.CoreCmpPartialEqRegisterFd.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::RegisterFd}]
    Source: 'src/common/abi/src/lib.rs', lines 346:29-346:38 -/
@[reducible]
def RegisterFd.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq RegisterFd := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RegisterFd}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 346:40-346:42
    Visibility: public -/
def RegisterFd.Insts.CoreCmpEq.assert_fields_are_eq
  (self : RegisterFd) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RegisterFd}]
    Source: 'src/common/abi/src/lib.rs', lines 346:40-346:42 -/
@[reducible]
def RegisterFd.Insts.CoreCmpEq : core.cmp.Eq RegisterFd := {
  partialEqInst := RegisterFd.Insts.CoreCmpPartialEqRegisterFd
  assert_fields_are_eq := RegisterFd.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RegisterFd}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 352:4-352:26
    Visibility: public -/
@[global_simps, irreducible]
def RegisterFd.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 4#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RegisterFd}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 358:4-363:5
    Visibility: public -/
def RegisterFd.Insts.Nv_rs_abiWire.encode
  (self : RegisterFd) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes RegisterFd.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.I32.to_le_bytes self.ctl_fd)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    ok (core.result.Result.Ok (), bytes2)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RegisterFd}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 353:4-357:5
    Visibility: public -/
def RegisterFd.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result RegisterFd WireError)
  := do
  let r ← check bytes RegisterFd.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let ctl_fd ← lift (core.num.I32.from_le_bytes a)
    ok (core.result.Result.Ok { ctl_fd })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      RegisterFd (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RegisterFd}]
    Source: 'src/common/abi/src/lib.rs', lines 351:0-364:1 -/
@[reducible]
def RegisterFd.Insts.Nv_rs_abiWire : Wire RegisterFd := {
  SIZE := ok RegisterFd.Insts.Nv_rs_abiWire.SIZE
  decode := RegisterFd.Insts.Nv_rs_abiWire.decode
  encode := RegisterFd.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::ExportDmaBuf]
    Source: 'src/common/abi/src/lib.rs', lines 367:0-380:1
    Visibility: public -/
structure ExportDmaBuf where
  fd : Std.I32
  h_client : Std.U32
  total_objects : Std.U32
  num_objects : Std.U32
  index : Std.U32
  total_size : Std.U64
  mapping_type : Std.U8
  allow_mmap : Std.U8
  handles : Array Std.U32 128#usize
  offsets : Array Std.U64 128#usize
  sizes : Array Std.U64 128#usize
  status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::ExportDmaBuf}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 365:9-365:14
    Visibility: public -/
def ExportDmaBuf.Insts.CoreCloneClone.clone
  (self : ExportDmaBuf) : Result ExportDmaBuf := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::ExportDmaBuf}]
    Source: 'src/common/abi/src/lib.rs', lines 365:9-365:14 -/
@[reducible]
def ExportDmaBuf.Insts.CoreCloneClone : core.clone.Clone ExportDmaBuf := {
  clone := ExportDmaBuf.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::ExportDmaBuf}]
    Source: 'src/common/abi/src/lib.rs', lines 365:16-365:20 -/
@[reducible]
def ExportDmaBuf.Insts.CoreMarkerCopy : core.marker.Copy ExportDmaBuf := {
  cloneInst := ExportDmaBuf.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::ExportDmaBuf}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 365:22-365:27
    Visibility: public -/
def ExportDmaBuf.Insts.CoreFmtDebug.fmt
  (self : ExportDmaBuf) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugI32 self.fd
  let dyn1 := Dyn.mk _ core.fmt.DebugU32 self.h_client
  let dyn2 := Dyn.mk _ core.fmt.DebugU32 self.total_objects
  let dyn3 := Dyn.mk _ core.fmt.DebugU32 self.num_objects
  let dyn4 := Dyn.mk _ core.fmt.DebugU32 self.index
  let dyn5 := Dyn.mk _ core.fmt.DebugU64 self.total_size
  let dyn6 := Dyn.mk _ core.fmt.DebugU8 self.mapping_type
  let dyn7 := Dyn.mk _ core.fmt.DebugU8 self.allow_mmap
  let dyn8 :=
    Dyn.mk _ (Array.Insts.CoreFmtDebug 128#usize core.fmt.DebugU32)
      self.handles
  let dyn9 :=
    Dyn.mk _ (Array.Insts.CoreFmtDebug 128#usize core.fmt.DebugU64)
      self.offsets
  let dyn10 :=
    Dyn.mk _ (Array.Insts.CoreFmtDebug 128#usize core.fmt.DebugU64) self.sizes
  let dyn11 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.status
  let s :=
    Array.to_slice
      (Array.make 12#usize [
        dyn, dyn1, dyn2, dyn3, dyn4, dyn5, dyn6, dyn7, dyn8, dyn9, dyn10, dyn11
        ])
  core.fmt.Formatter.debug_struct_fields_finish f (toStr
    "ExportDmaBuf fd h_client total_objects num_objects index total_size mapping_type allow_mmap handles offsets sizes status")
    s

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::ExportDmaBuf}]
    Source: 'src/common/abi/src/lib.rs', lines 365:22-365:27 -/
@[reducible]
def ExportDmaBuf.Insts.CoreFmtDebug : core.fmt.Debug ExportDmaBuf := {
  fmt := ExportDmaBuf.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::ExportDmaBuf> for nv_rs_abi::ExportDmaBuf}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 365:29-365:38
    Visibility: public -/
def ExportDmaBuf.Insts.CoreCmpPartialEqExportDmaBuf.eq
  (self : ExportDmaBuf) (other : ExportDmaBuf) : Result Bool := do
  if self.fd = other.fd
  then
    if self.h_client = other.h_client
    then
      if self.total_objects = other.total_objects
      then
        if self.num_objects = other.num_objects
        then
          if self.index = other.index
          then
            if self.total_size = other.total_size
            then
              if self.mapping_type = other.mapping_type
              then
                if self.allow_mmap = other.allow_mmap
                then
                  if self.status = other.status
                  then
                    let b ←
                      core.array.equality.PartialEqArray.eq
                        core.cmp.PartialEqU32 self.handles other.handles
                    if b
                    then
                      let b1 ←
                        core.array.equality.PartialEqArray.eq
                          core.cmp.PartialEqU64 self.offsets other.offsets
                      if b1
                      then
                        core.array.equality.PartialEqArray.eq
                          core.cmp.PartialEqU64 self.sizes other.sizes
                      else ok false
                    else ok false
                  else ok false
                else ok false
              else ok false
            else ok false
          else ok false
        else ok false
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::ExportDmaBuf> for nv_rs_abi::ExportDmaBuf}]
    Source: 'src/common/abi/src/lib.rs', lines 365:29-365:38 -/
@[reducible]
def ExportDmaBuf.Insts.CoreCmpPartialEqExportDmaBuf : core.cmp.PartialEq
  ExportDmaBuf ExportDmaBuf := {
  eq := ExportDmaBuf.Insts.CoreCmpPartialEqExportDmaBuf.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::ExportDmaBuf}]
    Source: 'src/common/abi/src/lib.rs', lines 365:29-365:38 -/
@[reducible]
def ExportDmaBuf.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq ExportDmaBuf := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::ExportDmaBuf}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 365:40-365:42
    Visibility: public -/
def ExportDmaBuf.Insts.CoreCmpEq.assert_fields_are_eq
  (self : ExportDmaBuf) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::ExportDmaBuf}]
    Source: 'src/common/abi/src/lib.rs', lines 365:40-365:42 -/
@[reducible]
def ExportDmaBuf.Insts.CoreCmpEq : core.cmp.Eq ExportDmaBuf := {
  partialEqInst := ExportDmaBuf.Insts.CoreCmpPartialEqExportDmaBuf
  assert_fields_are_eq := ExportDmaBuf.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 382:4-382:29
    Visibility: public -/
@[global_simps, irreducible]
def ExportDmaBuf.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 2608#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::encode]: loop body 0:
    Source: 'src/common/abi/src/lib.rs', lines 433:8-435:9
    Visibility: public -/
@[rust_loop_body]
def ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop0.body
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter
  Std.U32)) (bytes : Slice Std.U8) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.Iter Std.U32)) × (Slice Std.U8)) (Slice Std.U8))
  := do
  let (o, iter1) ←
    core.iter.adapters.enumerate.IteratorEnumerate.next
      (core.iter.traits.iterator.IteratorSliceIter Std.U32) iter
  match o with
  | none => ok (done bytes)
  | some p =>
    let (i, value) := p
    let i1 ← i * 4#usize
    let i2 ← 36#usize + i1
    let i3 ← i + 1#usize
    let i4 ← i3 * 4#usize
    let i5 ← 36#usize + i4
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
        { start := i2, «end» := i5 }
    let a ← lift (core.num.U32.to_le_bytes value)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes1 := index_mut_back s2
    ok (cont (iter1, bytes1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::encode]: loop 0:
    Source: 'src/common/abi/src/lib.rs', lines 433:8-435:9
    Visibility: public -/
@[rust_loop]
def ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop0
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter
  Std.U32)) (bytes : Slice Std.U8) :
  Result (Slice Std.U8)
  := do
  loop
    (fun (iter1, bytes1) => ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop0.body
      iter1 bytes1)
    (iter, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::encode]: loop body 1:
    Source: 'src/common/abi/src/lib.rs', lines 436:8-438:9
    Visibility: public -/
@[rust_loop_body]
def ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop1.body
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter
  Std.U64)) (bytes : Slice Std.U8) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.Iter Std.U64)) × (Slice Std.U8)) (Slice Std.U8))
  := do
  let (o, iter1) ←
    core.iter.adapters.enumerate.IteratorEnumerate.next
      (core.iter.traits.iterator.IteratorSliceIter Std.U64) iter
  match o with
  | none => ok (done bytes)
  | some p =>
    let (i, value) := p
    let i1 ← i * 8#usize
    let i2 ← 552#usize + i1
    let i3 ← i + 1#usize
    let i4 ← i3 * 8#usize
    let i5 ← 552#usize + i4
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
        { start := i2, «end» := i5 }
    let a ← lift (core.num.U64.to_le_bytes value)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes1 := index_mut_back s2
    ok (cont (iter1, bytes1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::encode]: loop 1:
    Source: 'src/common/abi/src/lib.rs', lines 436:8-438:9
    Visibility: public -/
@[rust_loop]
def ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop1
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter
  Std.U64)) (bytes : Slice Std.U8) :
  Result (Slice Std.U8)
  := do
  loop
    (fun (iter1, bytes1) => ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop1.body
      iter1 bytes1)
    (iter, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::encode]: loop body 2:
    Source: 'src/common/abi/src/lib.rs', lines 439:8-441:9
    Visibility: public -/
@[rust_loop_body]
def ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop2.body
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter
  Std.U64)) (bytes : Slice Std.U8) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.Iter Std.U64)) × (Slice Std.U8)) (Slice Std.U8))
  := do
  let (o, iter1) ←
    core.iter.adapters.enumerate.IteratorEnumerate.next
      (core.iter.traits.iterator.IteratorSliceIter Std.U64) iter
  match o with
  | none => ok (done bytes)
  | some p =>
    let (i, value) := p
    let i1 ← i * 8#usize
    let i2 ← 1576#usize + i1
    let i3 ← i + 1#usize
    let i4 ← i3 * 8#usize
    let i5 ← 1576#usize + i4
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes
        { start := i2, «end» := i5 }
    let a ← lift (core.num.U64.to_le_bytes value)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes1 := index_mut_back s2
    ok (cont (iter1, bytes1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::encode]: loop 2:
    Source: 'src/common/abi/src/lib.rs', lines 439:8-441:9
    Visibility: public -/
@[rust_loop]
def ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop2
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter
  Std.U64)) (bytes : Slice Std.U8) :
  Result (Slice Std.U8)
  := do
  loop
    (fun (iter1, bytes1) => ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop2.body
      iter1 bytes1)
    (iter, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 422:4-444:5
    Visibility: public -/
def ExportDmaBuf.Insts.Nv_rs_abiWire.encode
  (self : ExportDmaBuf) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes ExportDmaBuf.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.I32.to_le_bytes self.fd)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.h_client)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 8#usize, «end» := 12#usize }
    let a2 ← lift (core.num.U32.to_le_bytes self.total_objects)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    let (s9, index_mut_back3) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
        { start := 12#usize, «end» := 16#usize }
    let a3 ← lift (core.num.U32.to_le_bytes self.num_objects)
    let s10 ← lift (Array.to_slice a3)
    let s11 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s9 s10
    let bytes5 := index_mut_back3 s11
    let (s12, index_mut_back4) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes5
        { start := 16#usize, «end» := 20#usize }
    let a4 ← lift (core.num.U32.to_le_bytes self.index)
    let s13 ← lift (Array.to_slice a4)
    let s14 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s12 s13
    let bytes6 := index_mut_back4 s14
    let (s15, index_mut_back5) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes6
        { start := 24#usize, «end» := 32#usize }
    let a5 ← lift (core.num.U64.to_le_bytes self.total_size)
    let s16 ← lift (Array.to_slice a5)
    let s17 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s15 s16
    let bytes7 := index_mut_back5 s17
    let (s18, index_mut_back6) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes7
        { start := 32#usize, «end» := 33#usize }
    let a6 ← lift (core.num.U8.to_le_bytes self.mapping_type)
    let s19 ← lift (Array.to_slice a6)
    let s20 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s18 s19
    let bytes8 := index_mut_back6 s20
    let (s21, index_mut_back7) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes8
        { start := 33#usize, «end» := 34#usize }
    let a7 ← lift (core.num.U8.to_le_bytes self.allow_mmap)
    let s22 ← lift (Array.to_slice a7)
    let s23 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s21 s22
    let s24 ← lift (Array.to_slice self.handles)
    let i ← core.slice.Slice.iter s24
    let iter ←
      core.iter.traits.iterator.Iterator.enumerate.trait_default
        (core.iter.traits.iterator.IteratorSliceIter Std.U32) i
    let bytes9 := index_mut_back7 s23
    let bytes10 ← ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop0 iter bytes9
    let s25 ← lift (Array.to_slice self.offsets)
    let i1 ← core.slice.Slice.iter s25
    let iter1 ←
      core.iter.traits.iterator.Iterator.enumerate.trait_default
        (core.iter.traits.iterator.IteratorSliceIter Std.U64) i1
    let bytes11 ← ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop1 iter1 bytes10
    let s26 ← lift (Array.to_slice self.sizes)
    let i2 ← core.slice.Slice.iter s26
    let iter2 ←
      core.iter.traits.iterator.Iterator.enumerate.trait_default
        (core.iter.traits.iterator.IteratorSliceIter Std.U64) i2
    let bytes12 ← ExportDmaBuf.Insts.Nv_rs_abiWire.encode_loop2 iter2 bytes11
    let (s27, index_mut_back8) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes12
        { start := 2600#usize, «end» := 2604#usize }
    let a8 ← lift (core.num.U32.to_le_bytes self.status)
    let s28 ← lift (Array.to_slice a8)
    let s29 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s27 s28
    let bytes13 := index_mut_back8 s29
    ok (core.result.Result.Ok (), bytes13)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::decode]: loop body 0:
    Source: 'src/common/abi/src/lib.rs', lines 394:8-396:9
    Visibility: public -/
@[rust_loop_body]
def ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop0.body
  (bytes : Slice Std.U8)
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U32))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U32) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U32)) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U32)) ×
    (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut Std.U32)
    → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U32))) (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U32) → core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U32)))
  := do
  let (o, iter1, next_back) ←
    nextMut iter
  match o with
  | none => ok (done (fun e => let e1 := next_back e none
                               back e1))
  | some p =>
    let (i, _) := p
    let i1 ← i * 4#usize
    let i2 ← 36#usize + i1
    let i3 ← i + 1#usize
    let i4 ← i3 * 4#usize
    let i5 ← 36#usize + i4
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := i2, «end» := i5 }
    let r ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r
    let value ← lift (core.num.U32.from_le_bytes a)
    ok (cont (iter1, fun e => let e1 := next_back e (some (i, value))
                              back e1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::decode]: loop 0:
    Source: 'src/common/abi/src/lib.rs', lines 394:8-396:9
    Visibility: public -/
@[rust_loop]
def ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop0
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U32))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U32) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U32)) (bytes : Slice Std.U8) :
  Result (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U32) → core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U32))
  := do
  loop
    (fun (iter1, back1) => ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop0.body
      bytes iter1 back1)
    (iter, back)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::decode]: loop body 1:
    Source: 'src/common/abi/src/lib.rs', lines 398:8-400:9
    Visibility: public -/
@[rust_loop_body]
def ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop1.body
  (bytes : Slice Std.U8)
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64)) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U64)) ×
    (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut Std.U64)
    → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U64))) (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U64) → core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U64)))
  := do
  let (o, iter1, next_back) ←
    nextMut iter
  match o with
  | none => ok (done (fun e => let e1 := next_back e none
                               back e1))
  | some p =>
    let (i, _) := p
    let i1 ← i * 8#usize
    let i2 ← 552#usize + i1
    let i3 ← i + 1#usize
    let i4 ← i3 * 8#usize
    let i5 ← 552#usize + i4
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := i2, «end» := i5 }
    let r ←
      core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r
    let value ← lift (core.num.U64.from_le_bytes a)
    ok (cont (iter1, fun e => let e1 := next_back e (some (i, value))
                              back e1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::decode]: loop 1:
    Source: 'src/common/abi/src/lib.rs', lines 398:8-400:9
    Visibility: public -/
@[rust_loop]
def ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop1
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64)) (bytes : Slice Std.U8) :
  Result (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U64) → core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U64))
  := do
  loop
    (fun (iter1, back1) => ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop1.body
      bytes iter1 back1)
    (iter, back)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::decode]: loop body 2:
    Source: 'src/common/abi/src/lib.rs', lines 402:8-405:9
    Visibility: public -/
@[rust_loop_body]
def ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop2.body
  (bytes : Slice Std.U8)
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64)) :
  Result (ControlFlow ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U64)) ×
    (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut Std.U64)
    → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U64))) ((core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U64)) ×
    (core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut Std.U64)
    → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U64))))
  := do
  let (o, iter1, next_back) ←
    nextMut iter
  match o with
  | none => ok (done (iter1, fun e => let e1 := next_back e none
                                      back e1))
  | some p =>
    let (i, _) := p
    let i1 ← i * 8#usize
    let i2 ← 1576#usize + i1
    let i3 ← i + 1#usize
    let i4 ← i3 * 8#usize
    let i5 ← 1576#usize + i4
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := i2, «end» := i5 }
    let r ←
      core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r
    let value ← lift (core.num.U64.from_le_bytes a)
    ok (cont (iter1, fun e => let e1 := next_back e (some (i, value))
                              back e1))

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::decode]: loop 2:
    Source: 'src/common/abi/src/lib.rs', lines 402:8-405:9
    Visibility: public -/
@[rust_loop]
def ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop2
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64))
  (back : core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64) → core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
  Std.U64)) (bytes : Slice Std.U8) :
  Result ((core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut
    Std.U64)) × (core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.IterMut Std.U64) →
    core.iter.adapters.enumerate.Enumerate (core.slice.iter.IterMut Std.U64)))
  := do
  loop
    (fun (iter1, back1) => ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop2.body
      bytes iter1 back1)
    (iter, back)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 383:4-421:5
    Visibility: public -/
def ExportDmaBuf.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result ExportDmaBuf WireError)
  := do
  let r ← check bytes ExportDmaBuf.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let fd ← lift (core.num.I32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let h_client ← lift (core.num.U32.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 12#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let total_objects ← lift (core.num.U32.from_le_bytes a2)
    let s3 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 12#usize, «end» := 16#usize }
    let r4 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s3
    let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
    let num_objects ← lift (core.num.U32.from_le_bytes a3)
    let s4 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 16#usize, «end» := 20#usize }
    let r5 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s4
    let a4 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r5
    let index ← lift (core.num.U32.from_le_bytes a4)
    let s5 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 24#usize, «end» := 32#usize }
    let r6 ←
      core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s5
    let a5 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r6
    let total_size ← lift (core.num.U64.from_le_bytes a5)
    let s6 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 32#usize, «end» := 33#usize }
    let r7 ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s6
    let a6 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r7
    let mapping_type ← lift (core.num.U8.from_le_bytes a6)
    let s7 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 33#usize, «end» := 34#usize }
    let r8 ←
      core.array.TryFromArrayCopySlice.try_from 1#usize core.marker.CopyU8 s7
    let a7 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r8
    let allow_mmap ← lift (core.num.U8.from_le_bytes a7)
    let handles := Array.repeat 128#usize 0#u32
    let (s8, to_slice_mut_back) ← lift (Array.to_slice_mut handles)
    let (im, iter_mut_back) ← core.slice.Slice.iter_mut s8
    let (iter, trait_default_back) ←
      enumerateMut im
    let back ←
      ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop0 iter (fun e => e) bytes
    let offsets := Array.repeat 128#usize 0#u64
    let (s9, to_slice_mut_back1) ← lift (Array.to_slice_mut offsets)
    let (im1, iter_mut_back1) ← core.slice.Slice.iter_mut s9
    let (iter1, trait_default_back1) ←
      enumerateMut im1
    let back1 ←
      ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop1 iter1 (fun e => e) bytes
    let sizes := Array.repeat 128#usize 0#u64
    let (s10, to_slice_mut_back2) ← lift (Array.to_slice_mut sizes)
    let (im2, iter_mut_back2) ← core.slice.Slice.iter_mut s10
    let (iter2, trait_default_back2) ←
      enumerateMut im2
    let (e, back2) ←
      ExportDmaBuf.Insts.Nv_rs_abiWire.decode_loop2 iter2 (fun e1 => e1) bytes
    let s11 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 2600#usize, «end» := 2604#usize }
    let r9 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s11
    let a8 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r9
    let status ← lift (core.num.U32.from_le_bytes a8)
    let im3 := trait_default_back (back iter)
    let s12 := iter_mut_back im3
    let handles1 := to_slice_mut_back s12
    let im4 := trait_default_back1 (back1 iter1)
    let s13 := iter_mut_back1 im4
    let offsets1 := to_slice_mut_back1 s13
    let e1 := back2 e
    let im5 := trait_default_back2 e1
    let s14 := iter_mut_back2 im5
    let sizes1 := to_slice_mut_back2 s14
    ok (core.result.Result.Ok
      {
        fd,
        h_client,
        total_objects,
        num_objects,
        index,
        total_size,
        mapping_type,
        allow_mmap,
        handles := handles1,
        offsets := offsets1,
        sizes := sizes1,
        status
      })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      ExportDmaBuf (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::ExportDmaBuf}]
    Source: 'src/common/abi/src/lib.rs', lines 381:0-445:1 -/
@[reducible]
def ExportDmaBuf.Insts.Nv_rs_abiWire : Wire ExportDmaBuf := {
  SIZE := ok ExportDmaBuf.Insts.Nv_rs_abiWire.SIZE
  decode := ExportDmaBuf.Insts.Nv_rs_abiWire.decode
  encode := ExportDmaBuf.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::WaitOpenComplete]
    Source: 'src/common/abi/src/lib.rs', lines 448:0-451:1
    Visibility: public -/
structure WaitOpenComplete where
  rc : Std.I32
  adapter_status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::WaitOpenComplete}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 446:9-446:14
    Visibility: public -/
def WaitOpenComplete.Insts.CoreCloneClone.clone
  (self : WaitOpenComplete) : Result WaitOpenComplete := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::WaitOpenComplete}]
    Source: 'src/common/abi/src/lib.rs', lines 446:9-446:14 -/
@[reducible]
def WaitOpenComplete.Insts.CoreCloneClone : core.clone.Clone WaitOpenComplete
  := {
  clone := WaitOpenComplete.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::WaitOpenComplete}]
    Source: 'src/common/abi/src/lib.rs', lines 446:16-446:20 -/
@[reducible]
def WaitOpenComplete.Insts.CoreMarkerCopy : core.marker.Copy WaitOpenComplete
  := {
  cloneInst := WaitOpenComplete.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::WaitOpenComplete}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 446:22-446:27
    Visibility: public -/
def WaitOpenComplete.Insts.CoreFmtDebug.fmt
  (self : WaitOpenComplete) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugI32 self.rc
  let dyn1 :=
    Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.adapter_status
  core.fmt.Formatter.debug_struct_field2_finish f (toStr
    "WaitOpenComplete rc adapter_status") dyn dyn1

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::WaitOpenComplete}]
    Source: 'src/common/abi/src/lib.rs', lines 446:22-446:27 -/
@[reducible]
def WaitOpenComplete.Insts.CoreFmtDebug : core.fmt.Debug WaitOpenComplete := {
  fmt := WaitOpenComplete.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::WaitOpenComplete> for nv_rs_abi::WaitOpenComplete}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 446:29-446:38
    Visibility: public -/
def WaitOpenComplete.Insts.CoreCmpPartialEqWaitOpenComplete.eq
  (self : WaitOpenComplete) (other : WaitOpenComplete) : Result Bool := do
  if self.rc = other.rc
  then ok (self.adapter_status = other.adapter_status)
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::WaitOpenComplete> for nv_rs_abi::WaitOpenComplete}]
    Source: 'src/common/abi/src/lib.rs', lines 446:29-446:38 -/
@[reducible]
def WaitOpenComplete.Insts.CoreCmpPartialEqWaitOpenComplete :
  core.cmp.PartialEq WaitOpenComplete WaitOpenComplete := {
  eq := WaitOpenComplete.Insts.CoreCmpPartialEqWaitOpenComplete.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::WaitOpenComplete}]
    Source: 'src/common/abi/src/lib.rs', lines 446:29-446:38 -/
@[reducible]
def WaitOpenComplete.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq WaitOpenComplete := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::WaitOpenComplete}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 446:40-446:42
    Visibility: public -/
def WaitOpenComplete.Insts.CoreCmpEq.assert_fields_are_eq
  (self : WaitOpenComplete) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::WaitOpenComplete}]
    Source: 'src/common/abi/src/lib.rs', lines 446:40-446:42 -/
@[reducible]
def WaitOpenComplete.Insts.CoreCmpEq : core.cmp.Eq WaitOpenComplete := {
  partialEqInst := WaitOpenComplete.Insts.CoreCmpPartialEqWaitOpenComplete
  assert_fields_are_eq := WaitOpenComplete.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::WaitOpenComplete}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 453:4-453:26
    Visibility: public -/
@[global_simps, irreducible]
def WaitOpenComplete.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 8#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::WaitOpenComplete}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 460:4-466:5
    Visibility: public -/
def WaitOpenComplete.Insts.Nv_rs_abiWire.encode
  (self : WaitOpenComplete) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes WaitOpenComplete.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.I32.to_le_bytes self.rc)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.adapter_status)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    ok (core.result.Result.Ok (), bytes3)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::WaitOpenComplete}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 454:4-459:5
    Visibility: public -/
def WaitOpenComplete.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result WaitOpenComplete WireError)
  := do
  let r ← check bytes WaitOpenComplete.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let rc ← lift (core.num.I32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let adapter_status ← lift (core.num.U32.from_le_bytes a1)
    ok (core.result.Result.Ok { rc, adapter_status })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      WaitOpenComplete (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::WaitOpenComplete}]
    Source: 'src/common/abi/src/lib.rs', lines 452:0-467:1 -/
@[reducible]
def WaitOpenComplete.Insts.Nv_rs_abiWire : Wire WaitOpenComplete := {
  SIZE := ok WaitOpenComplete.Insts.Nv_rs_abiWire.SIZE
  decode := WaitOpenComplete.Insts.Nv_rs_abiWire.decode
  encode := WaitOpenComplete.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::RmControl]
    Source: 'src/common/abi/src/lib.rs', lines 470:0-478:1
    Visibility: public -/
structure RmControl where
  h_client : Std.U32
  h_object : Std.U32
  cmd : Std.U32
  flags : Std.U32
  params : Std.U64
  params_size : Std.U32
  status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RmControl}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 468:9-468:14
    Visibility: public -/
def RmControl.Insts.CoreCloneClone.clone
  (self : RmControl) : Result RmControl := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RmControl}]
    Source: 'src/common/abi/src/lib.rs', lines 468:9-468:14 -/
@[reducible]
def RmControl.Insts.CoreCloneClone : core.clone.Clone RmControl := {
  clone := RmControl.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::RmControl}]
    Source: 'src/common/abi/src/lib.rs', lines 468:16-468:20 -/
@[reducible]
def RmControl.Insts.CoreMarkerCopy : core.marker.Copy RmControl := {
  cloneInst := RmControl.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RmControl}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 468:22-468:27
    Visibility: public -/
def RmControl.Insts.CoreFmtDebug.fmt
  (self : RmControl) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.h_client
  let dyn1 := Dyn.mk _ core.fmt.DebugU32 self.h_object
  let dyn2 := Dyn.mk _ core.fmt.DebugU32 self.cmd
  let dyn3 := Dyn.mk _ core.fmt.DebugU32 self.flags
  let dyn4 := Dyn.mk _ core.fmt.DebugU64 self.params
  let dyn5 := Dyn.mk _ core.fmt.DebugU32 self.params_size
  let dyn6 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.status
  let s :=
    Array.to_slice
      (Array.make 7#usize [ dyn, dyn1, dyn2, dyn3, dyn4, dyn5, dyn6 ])
  core.fmt.Formatter.debug_struct_fields_finish f (toStr
    "RmControl h_client h_object cmd flags params params_size status") s

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RmControl}]
    Source: 'src/common/abi/src/lib.rs', lines 468:22-468:27 -/
@[reducible]
def RmControl.Insts.CoreFmtDebug : core.fmt.Debug RmControl := {
  fmt := RmControl.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RmControl> for nv_rs_abi::RmControl}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 468:29-468:38
    Visibility: public -/
def RmControl.Insts.CoreCmpPartialEqRmControl.eq
  (self : RmControl) (other : RmControl) : Result Bool := do
  if self.h_client = other.h_client
  then
    if self.h_object = other.h_object
    then
      if self.cmd = other.cmd
      then
        if self.flags = other.flags
        then
          if self.params = other.params
          then
            if self.params_size = other.params_size
            then ok (self.status = other.status)
            else ok false
          else ok false
        else ok false
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RmControl> for nv_rs_abi::RmControl}]
    Source: 'src/common/abi/src/lib.rs', lines 468:29-468:38 -/
@[reducible]
def RmControl.Insts.CoreCmpPartialEqRmControl : core.cmp.PartialEq RmControl
  RmControl := {
  eq := RmControl.Insts.CoreCmpPartialEqRmControl.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::RmControl}]
    Source: 'src/common/abi/src/lib.rs', lines 468:29-468:38 -/
@[reducible]
def RmControl.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq RmControl := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RmControl}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 468:40-468:42
    Visibility: public -/
def RmControl.Insts.CoreCmpEq.assert_fields_are_eq
  (self : RmControl) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RmControl}]
    Source: 'src/common/abi/src/lib.rs', lines 468:40-468:42 -/
@[reducible]
def RmControl.Insts.CoreCmpEq : core.cmp.Eq RmControl := {
  partialEqInst := RmControl.Insts.CoreCmpPartialEqRmControl
  assert_fields_are_eq := RmControl.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmControl}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 480:4-480:27
    Visibility: public -/
@[global_simps, irreducible]
def RmControl.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 32#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmControl}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 500:4-511:5
    Visibility: public -/
def RmControl.Insts.Nv_rs_abiWire.encode
  (self : RmControl) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes RmControl.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.h_client)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.h_object)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 8#usize, «end» := 12#usize }
    let a2 ← lift (core.num.U32.to_le_bytes self.cmd)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    let (s9, index_mut_back3) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
        { start := 12#usize, «end» := 16#usize }
    let a3 ← lift (core.num.U32.to_le_bytes self.flags)
    let s10 ← lift (Array.to_slice a3)
    let s11 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s9 s10
    let bytes5 := index_mut_back3 s11
    let (s12, index_mut_back4) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes5
        { start := 16#usize, «end» := 24#usize }
    let a4 ← lift (core.num.U64.to_le_bytes self.params)
    let s13 ← lift (Array.to_slice a4)
    let s14 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s12 s13
    let bytes6 := index_mut_back4 s14
    let (s15, index_mut_back5) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes6
        { start := 24#usize, «end» := 28#usize }
    let a5 ← lift (core.num.U32.to_le_bytes self.params_size)
    let s16 ← lift (Array.to_slice a5)
    let s17 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s15 s16
    let bytes7 := index_mut_back5 s17
    let (s18, index_mut_back6) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes7
        { start := 28#usize, «end» := 32#usize }
    let a6 ← lift (core.num.U32.to_le_bytes self.status)
    let s19 ← lift (Array.to_slice a6)
    let s20 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s18 s19
    let bytes8 := index_mut_back6 s20
    ok (core.result.Result.Ok (), bytes8)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmControl}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 481:4-499:5
    Visibility: public -/
def RmControl.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) :
  Result (core.result.Result RmControl WireError)
  := do
  let r ← check bytes RmControl.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let h_client ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let h_object ← lift (core.num.U32.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 12#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let cmd ← lift (core.num.U32.from_le_bytes a2)
    let s3 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 12#usize, «end» := 16#usize }
    let r4 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s3
    let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
    let flags ← lift (core.num.U32.from_le_bytes a3)
    let s4 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 16#usize, «end» := 24#usize }
    let r5 ←
      core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s4
    let a4 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r5
    let params ← lift (core.num.U64.from_le_bytes a4)
    let s5 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 24#usize, «end» := 28#usize }
    let r6 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s5
    let a5 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r6
    let params_size ← lift (core.num.U32.from_le_bytes a5)
    let s6 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 28#usize, «end» := 32#usize }
    let r7 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s6
    let a6 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r7
    let status ← lift (core.num.U32.from_le_bytes a6)
    ok (core.result.Result.Ok
      { h_client, h_object, cmd, flags, params, params_size, status })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      RmControl (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmControl}]
    Source: 'src/common/abi/src/lib.rs', lines 479:0-512:1 -/
@[reducible]
def RmControl.Insts.Nv_rs_abiWire : Wire RmControl := {
  SIZE := ok RmControl.Insts.Nv_rs_abiWire.SIZE
  decode := RmControl.Insts.Nv_rs_abiWire.decode
  encode := RmControl.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::RmAlloc]
    Source: 'src/common/abi/src/lib.rs', lines 515:0-525:1
    Visibility: public -/
structure RmAlloc where
  h_root : Std.U32
  h_parent : Std.U32
  h_new : Std.U32
  «class» : Std.U32
  params : Std.U64
  rights : Std.U64
  params_size : Std.U32
  flags : Std.U32
  status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RmAlloc}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 513:9-513:14
    Visibility: public -/
def RmAlloc.Insts.CoreCloneClone.clone (self : RmAlloc) : Result RmAlloc := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RmAlloc}]
    Source: 'src/common/abi/src/lib.rs', lines 513:9-513:14 -/
@[reducible]
def RmAlloc.Insts.CoreCloneClone : core.clone.Clone RmAlloc := {
  clone := RmAlloc.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::RmAlloc}]
    Source: 'src/common/abi/src/lib.rs', lines 513:16-513:20 -/
@[reducible]
def RmAlloc.Insts.CoreMarkerCopy : core.marker.Copy RmAlloc := {
  cloneInst := RmAlloc.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RmAlloc}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 513:22-513:27
    Visibility: public -/
def RmAlloc.Insts.CoreFmtDebug.fmt
  (self : RmAlloc) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.h_root
  let dyn1 := Dyn.mk _ core.fmt.DebugU32 self.h_parent
  let dyn2 := Dyn.mk _ core.fmt.DebugU32 self.h_new
  let dyn3 := Dyn.mk _ core.fmt.DebugU32 self.class
  let dyn4 := Dyn.mk _ core.fmt.DebugU64 self.params
  let dyn5 := Dyn.mk _ core.fmt.DebugU64 self.rights
  let dyn6 := Dyn.mk _ core.fmt.DebugU32 self.params_size
  let dyn7 := Dyn.mk _ core.fmt.DebugU32 self.flags
  let dyn8 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.status
  let s :=
    Array.to_slice
      (Array.make 9#usize [
        dyn, dyn1, dyn2, dyn3, dyn4, dyn5, dyn6, dyn7, dyn8
        ])
  core.fmt.Formatter.debug_struct_fields_finish f (toStr
    "RmAlloc h_root h_parent h_new class params rights params_size flags status")
    s

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RmAlloc}]
    Source: 'src/common/abi/src/lib.rs', lines 513:22-513:27 -/
@[reducible]
def RmAlloc.Insts.CoreFmtDebug : core.fmt.Debug RmAlloc := {
  fmt := RmAlloc.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RmAlloc> for nv_rs_abi::RmAlloc}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 513:29-513:38
    Visibility: public -/
def RmAlloc.Insts.CoreCmpPartialEqRmAlloc.eq
  (self : RmAlloc) (other : RmAlloc) : Result Bool := do
  if self.h_root = other.h_root
  then
    if self.h_parent = other.h_parent
    then
      if self.h_new = other.h_new
      then
        if self.class = other.class
        then
          if self.params = other.params
          then
            if self.rights = other.rights
            then
              if self.params_size = other.params_size
              then
                if self.flags = other.flags
                then ok (self.status = other.status)
                else ok false
              else ok false
            else ok false
          else ok false
        else ok false
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RmAlloc> for nv_rs_abi::RmAlloc}]
    Source: 'src/common/abi/src/lib.rs', lines 513:29-513:38 -/
@[reducible]
def RmAlloc.Insts.CoreCmpPartialEqRmAlloc : core.cmp.PartialEq RmAlloc RmAlloc
  := {
  eq := RmAlloc.Insts.CoreCmpPartialEqRmAlloc.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::RmAlloc}]
    Source: 'src/common/abi/src/lib.rs', lines 513:29-513:38 -/
@[reducible]
def RmAlloc.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq RmAlloc := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RmAlloc}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 513:40-513:42
    Visibility: public -/
def RmAlloc.Insts.CoreCmpEq.assert_fields_are_eq
  (self : RmAlloc) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RmAlloc}]
    Source: 'src/common/abi/src/lib.rs', lines 513:40-513:42 -/
@[reducible]
def RmAlloc.Insts.CoreCmpEq : core.cmp.Eq RmAlloc := {
  partialEqInst := RmAlloc.Insts.CoreCmpPartialEqRmAlloc
  assert_fields_are_eq := RmAlloc.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmAlloc}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 527:4-527:27
    Visibility: public -/
@[global_simps, irreducible]
def RmAlloc.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 48#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmAlloc}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 551:4-564:5
    Visibility: public -/
def RmAlloc.Insts.Nv_rs_abiWire.encode
  (self : RmAlloc) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes RmAlloc.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.h_root)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.h_parent)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 8#usize, «end» := 12#usize }
    let a2 ← lift (core.num.U32.to_le_bytes self.h_new)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    let (s9, index_mut_back3) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
        { start := 12#usize, «end» := 16#usize }
    let a3 ← lift (core.num.U32.to_le_bytes self.class)
    let s10 ← lift (Array.to_slice a3)
    let s11 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s9 s10
    let bytes5 := index_mut_back3 s11
    let (s12, index_mut_back4) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes5
        { start := 16#usize, «end» := 24#usize }
    let a4 ← lift (core.num.U64.to_le_bytes self.params)
    let s13 ← lift (Array.to_slice a4)
    let s14 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s12 s13
    let bytes6 := index_mut_back4 s14
    let (s15, index_mut_back5) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes6
        { start := 24#usize, «end» := 32#usize }
    let a5 ← lift (core.num.U64.to_le_bytes self.rights)
    let s16 ← lift (Array.to_slice a5)
    let s17 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s15 s16
    let bytes7 := index_mut_back5 s17
    let (s18, index_mut_back6) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes7
        { start := 32#usize, «end» := 36#usize }
    let a6 ← lift (core.num.U32.to_le_bytes self.params_size)
    let s19 ← lift (Array.to_slice a6)
    let s20 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s18 s19
    let bytes8 := index_mut_back6 s20
    let (s21, index_mut_back7) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes8
        { start := 36#usize, «end» := 40#usize }
    let a7 ← lift (core.num.U32.to_le_bytes self.flags)
    let s22 ← lift (Array.to_slice a7)
    let s23 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s21 s22
    let bytes9 := index_mut_back7 s23
    let (s24, index_mut_back8) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes9
        { start := 40#usize, «end» := 44#usize }
    let a8 ← lift (core.num.U32.to_le_bytes self.status)
    let s25 ← lift (Array.to_slice a8)
    let s26 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s24 s25
    let bytes10 := index_mut_back8 s26
    ok (core.result.Result.Ok (), bytes10)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmAlloc}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 528:4-550:5
    Visibility: public -/
def RmAlloc.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) : Result (core.result.Result RmAlloc WireError) := do
  let r ← check bytes RmAlloc.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let h_root ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let h_parent ← lift (core.num.U32.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 12#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let h_new ← lift (core.num.U32.from_le_bytes a2)
    let s3 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 12#usize, «end» := 16#usize }
    let r4 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s3
    let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
    let «class» ← lift (core.num.U32.from_le_bytes a3)
    let s4 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 16#usize, «end» := 24#usize }
    let r5 ←
      core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s4
    let a4 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r5
    let params ← lift (core.num.U64.from_le_bytes a4)
    let s5 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 24#usize, «end» := 32#usize }
    let r6 ←
      core.array.TryFromArrayCopySlice.try_from 8#usize core.marker.CopyU8 s5
    let a5 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r6
    let rights ← lift (core.num.U64.from_le_bytes a5)
    let s6 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 32#usize, «end» := 36#usize }
    let r7 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s6
    let a6 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r7
    let params_size ← lift (core.num.U32.from_le_bytes a6)
    let s7 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 36#usize, «end» := 40#usize }
    let r8 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s7
    let a7 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r8
    let flags ← lift (core.num.U32.from_le_bytes a7)
    let s8 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 40#usize, «end» := 44#usize }
    let r9 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s8
    let a8 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r9
    let status ← lift (core.num.U32.from_le_bytes a8)
    ok (core.result.Result.Ok
      {
        h_root,
        h_parent,
        h_new,
        «class»,
        params,
        rights,
        params_size,
        flags,
        status
      })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      RmAlloc (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmAlloc}]
    Source: 'src/common/abi/src/lib.rs', lines 526:0-565:1 -/
@[reducible]
def RmAlloc.Insts.Nv_rs_abiWire : Wire RmAlloc := {
  SIZE := ok RmAlloc.Insts.Nv_rs_abiWire.SIZE
  decode := RmAlloc.Insts.Nv_rs_abiWire.decode
  encode := RmAlloc.Insts.Nv_rs_abiWire.encode
}

/-- [nv_rs_abi::RmFree]
    Source: 'src/common/abi/src/lib.rs', lines 568:0-573:1
    Visibility: public -/
structure RmFree where
  h_root : Std.U32
  h_parent : Std.U32
  h_object : Std.U32
  status : Std.U32

/-- [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RmFree}::clone]:
    Source: 'src/common/abi/src/lib.rs', lines 566:9-566:14
    Visibility: public -/
def RmFree.Insts.CoreCloneClone.clone (self : RmFree) : Result RmFree := do
  ok self

/-- Trait implementation: [nv_rs_abi::{impl core::clone::Clone for nv_rs_abi::RmFree}]
    Source: 'src/common/abi/src/lib.rs', lines 566:9-566:14 -/
@[reducible]
def RmFree.Insts.CoreCloneClone : core.clone.Clone RmFree := {
  clone := RmFree.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::Copy for nv_rs_abi::RmFree}]
    Source: 'src/common/abi/src/lib.rs', lines 566:16-566:20 -/
@[reducible]
def RmFree.Insts.CoreMarkerCopy : core.marker.Copy RmFree := {
  cloneInst := RmFree.Insts.CoreCloneClone
}

/-- [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RmFree}::fmt]:
    Source: 'src/common/abi/src/lib.rs', lines 566:22-566:27
    Visibility: public -/
def RmFree.Insts.CoreFmtDebug.fmt
  (self : RmFree) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU32 self.h_root
  let dyn1 := Dyn.mk _ core.fmt.DebugU32 self.h_parent
  let dyn2 := Dyn.mk _ core.fmt.DebugU32 self.h_object
  let dyn3 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU32) self.status
  core.fmt.Formatter.debug_struct_field4_finish f (toStr
    "RmFree h_root h_parent h_object status") dyn dyn1 dyn2 dyn3

/-- Trait implementation: [nv_rs_abi::{impl core::fmt::Debug for nv_rs_abi::RmFree}]
    Source: 'src/common/abi/src/lib.rs', lines 566:22-566:27 -/
@[reducible]
def RmFree.Insts.CoreFmtDebug : core.fmt.Debug RmFree := {
  fmt := RmFree.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RmFree> for nv_rs_abi::RmFree}::eq]:
    Source: 'src/common/abi/src/lib.rs', lines 566:29-566:38
    Visibility: public -/
def RmFree.Insts.CoreCmpPartialEqRmFree.eq
  (self : RmFree) (other : RmFree) : Result Bool := do
  if self.h_root = other.h_root
  then
    if self.h_parent = other.h_parent
    then
      if self.h_object = other.h_object
      then ok (self.status = other.status)
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::PartialEq<nv_rs_abi::RmFree> for nv_rs_abi::RmFree}]
    Source: 'src/common/abi/src/lib.rs', lines 566:29-566:38 -/
@[reducible]
def RmFree.Insts.CoreCmpPartialEqRmFree : core.cmp.PartialEq RmFree RmFree := {
  eq := RmFree.Insts.CoreCmpPartialEqRmFree.eq
}

/-- Trait implementation: [nv_rs_abi::{impl core::marker::StructuralPartialEq for nv_rs_abi::RmFree}]
    Source: 'src/common/abi/src/lib.rs', lines 566:29-566:38 -/
@[reducible]
def RmFree.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq RmFree := {
}

/-- [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RmFree}::assert_fields_are_eq]:
    Source: 'src/common/abi/src/lib.rs', lines 566:40-566:42
    Visibility: public -/
def RmFree.Insts.CoreCmpEq.assert_fields_are_eq
  (self : RmFree) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_abi::{impl core::cmp::Eq for nv_rs_abi::RmFree}]
    Source: 'src/common/abi/src/lib.rs', lines 566:40-566:42 -/
@[reducible]
def RmFree.Insts.CoreCmpEq : core.cmp.Eq RmFree := {
  partialEqInst := RmFree.Insts.CoreCmpPartialEqRmFree
  assert_fields_are_eq := RmFree.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmFree}::SIZE]
    Source: 'src/common/abi/src/lib.rs', lines 575:4-575:27
    Visibility: public -/
@[global_simps, irreducible]
def RmFree.Insts.Nv_rs_abiWire.SIZE : Std.Usize := 16#usize

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmFree}::encode]:
    Source: 'src/common/abi/src/lib.rs', lines 589:4-597:5
    Visibility: public -/
def RmFree.Insts.Nv_rs_abiWire.encode
  (self : RmFree) (bytes : Slice Std.U8) :
  Result ((core.result.Result Unit WireError) × (Slice Std.U8))
  := do
  let r ← check bytes RmFree.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let bytes1 ← core.slice.Slice.fill core.clone.CloneU8 bytes 0#u8
    let (s, index_mut_back) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes1
        { start := 0#usize, «end» := 4#usize }
    let a ← lift (core.num.U32.to_le_bytes self.h_root)
    let s1 ← lift (Array.to_slice a)
    let s2 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s s1
    let bytes2 := index_mut_back s2
    let (s3, index_mut_back1) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes2
        { start := 4#usize, «end» := 8#usize }
    let a1 ← lift (core.num.U32.to_le_bytes self.h_parent)
    let s4 ← lift (Array.to_slice a1)
    let s5 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s3 s4
    let bytes3 := index_mut_back1 s5
    let (s6, index_mut_back2) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes3
        { start := 8#usize, «end» := 12#usize }
    let a2 ← lift (core.num.U32.to_le_bytes self.h_object)
    let s7 ← lift (Array.to_slice a2)
    let s8 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s6 s7
    let bytes4 := index_mut_back2 s8
    let (s9, index_mut_back3) ←
      core.slice.index.Slice.index_mut
        (core.slice.index.SliceIndexRangeUsizeSlice Std.U8) bytes4
        { start := 12#usize, «end» := 16#usize }
    let a3 ← lift (core.num.U32.to_le_bytes self.status)
    let s10 ← lift (Array.to_slice a3)
    let s11 ← core.slice.Slice.copy_from_slice core.marker.CopyU8 s9 s10
    let bytes5 := index_mut_back3 s11
    ok (core.result.Result.Ok (), bytes5)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame WireError) residual
    ok (r1, bytes)

/-- [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmFree}::decode]:
    Source: 'src/common/abi/src/lib.rs', lines 576:4-588:5
    Visibility: public -/
def RmFree.Insts.Nv_rs_abiWire.decode
  (bytes : Slice Std.U8) : Result (core.result.Result RmFree WireError) := do
  let r ← check bytes RmFree.Insts.Nv_rs_abiWire.SIZE
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue _ =>
    let s ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 0#usize, «end» := 4#usize }
    let r1 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s
    let a ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r1
    let h_root ← lift (core.num.U32.from_le_bytes a)
    let s1 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 4#usize, «end» := 8#usize }
    let r2 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s1
    let a1 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r2
    let h_parent ← lift (core.num.U32.from_le_bytes a1)
    let s2 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 8#usize, «end» := 12#usize }
    let r3 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s2
    let a2 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r3
    let h_object ← lift (core.num.U32.from_le_bytes a2)
    let s3 ←
      core.slice.index.Slice.index (core.slice.index.SliceIndexRangeUsizeSlice
        Std.U8) bytes { start := 12#usize, «end» := 16#usize }
    let r4 ←
      core.array.TryFromArrayCopySlice.try_from 4#usize core.marker.CopyU8 s3
    let a3 ← core.result.Result.unwrap core.fmt.DebugTryFromSliceError r4
    let status ← lift (core.num.U32.from_le_bytes a3)
    ok (core.result.Result.Ok { h_root, h_parent, h_object, status })
  | core.ops.control_flow.ControlFlow.Break residual =>
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
      RmFree (core.convert.FromSame WireError) residual

/-- Trait implementation: [nv_rs_abi::{impl nv_rs_abi::Wire for nv_rs_abi::RmFree}]
    Source: 'src/common/abi/src/lib.rs', lines 574:0-598:1 -/
@[reducible]
def RmFree.Insts.Nv_rs_abiWire : Wire RmFree := {
  SIZE := ok RmFree.Insts.Nv_rs_abiWire.SIZE
  decode := RmFree.Insts.Nv_rs_abiWire.decode
  encode := RmFree.Insts.Nv_rs_abiWire.encode
}

end nv_rs_abi
