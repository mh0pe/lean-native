-- Aeneas export with explicit standard library models from model_gv100.py.
-- [nv_rs_core]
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

/- You can remove the following line by using the CLI option `-all-computable`: -/
noncomputable section

namespace nv_rs_core

/-- [core::array::iter::IntoIter]
    Source: '/rustc/library/core/src/array/iter.rs', lines 20:0-20:38
    Name pattern: [core::array::iter::IntoIter]
    Visibility: public -/
@[rust_type "core::array::iter::IntoIter"]
abbrev core.array.iter.IntoIter (T : Type) (_ : Std.Usize) := List T

/-- [core::array::iter::{impl core::iter::traits::collect::IntoIterator<T, core::array::iter::IntoIter<T, N>> for [T; N]}::into_iter]:
    Source: '/rustc/library/core/src/array/iter.rs', lines 59:4-59:40
    Name pattern: [core::array::iter::{core::iter::traits::collect::IntoIterator<[@T; @N], @T, core::array::iter::IntoIter<@T, @N>>}::into_iter]
    Visibility: public -/
@[rust_fun
  "core::array::iter::{core::iter::traits::collect::IntoIterator<[@T; @N], @T, core::array::iter::IntoIter<@T, @N>>}::into_iter"]
def Array.Insts.CoreIterTraitsCollectIntoIteratorTIntoIter.into_iter {T : Type} {N : Std.Usize} (a : Array T N) : Result (core.array.iter.IntoIter T N) := ok a.val

/-- [core::array::iter::{impl core::iter::traits::iterator::Iterator<T> for core::array::iter::IntoIter<T, N>}::next]:
    Source: '/rustc/library/core/src/array/iter.rs', lines 245:4-245:44
    Name pattern: [core::array::iter::{core::iter::traits::iterator::Iterator<core::array::iter::IntoIter<@T, @N>, @T>}::next]
    Visibility: public -/
@[rust_fun
  "core::array::iter::{core::iter::traits::iterator::Iterator<core::array::iter::IntoIter<@T, @N>, @T>}::next"]
def core.array.iter.IntoIter.Insts.CoreIterTraitsIteratorIterator.next
    {T : Type} (xs : List T) : Result (Option T × List T) :=
  match xs with
  | [] => ok (none, [])
  | x :: rest => ok (some x, rest)

/-- [core::hint::black_box]:
    Source: '/rustc/library/core/src/hint.rs', lines 490:0-490:40
    Name pattern: [core::hint::black_box]
    Visibility: public -/
@[rust_fun "core::hint::black_box"]
def core.hint.black_box {T : Type} (x : T) : Result T := ok x

/-- [core::num::niche_types::NonZeroU32Inner]
    Source: '/rustc/library/core/src/num/niche_types.rs', lines 21:8-21:55; this code is generated from a macro invocation at: '/rustc/library/core/src/num/niche_types.rs', lines 117:0-142:1
    Name pattern: [core::num::niche_types::NonZeroU32Inner]
    Visibility: public -/
@[rust_type "core::num::niche_types::NonZeroU32Inner"]
abbrev core.num.niche_types.NonZeroU32Inner := { x : Std.U32 // x.val ≠ 0 }

/-- [core::num::niche_types::{impl core::clone::Clone for core::num::niche_types::NonZeroU32Inner}::clone]:
    Source: '/rustc/library/core/src/num/niche_types.rs', lines 18:17-18:22; this code is generated from a macro invocation at: '/rustc/library/core/src/num/niche_types.rs', lines 117:0-142:1
    Name pattern: [core::num::niche_types::{core::clone::Clone<core::num::niche_types::NonZeroU32Inner>}::clone]
    Visibility: public -/
@[rust_fun
  "core::num::niche_types::{core::clone::Clone<core::num::niche_types::NonZeroU32Inner>}::clone"]
def core.num.niche_types.NonZeroU32Inner.Insts.CoreCloneClone.clone (x : core.num.niche_types.NonZeroU32Inner) : Result core.num.niche_types.NonZeroU32Inner := ok x

/-- Trait implementation: [core::num::niche_types::{impl core::clone::Clone for core::num::niche_types::NonZeroU32Inner}]
    Source: '/rustc/library/core/src/num/niche_types.rs', lines 18:17-18:22; this code is generated from a macro invocation at: '/rustc/library/core/src/num/niche_types.rs', lines 117:0-142:1
    Name pattern: [core::clone::Clone<core::num::niche_types::NonZeroU32Inner>] -/
@[reducible, rust_trait_impl
  "core::clone::Clone<core::num::niche_types::NonZeroU32Inner>"]
def core.num.niche_types.NonZeroU32Inner.Insts.CoreCloneClone :
  core.clone.Clone core.num.niche_types.NonZeroU32Inner := {
  clone := core.num.niche_types.NonZeroU32Inner.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [core::num::niche_types::{impl core::marker::Copy for core::num::niche_types::NonZeroU32Inner}]
    Source: '/rustc/library/core/src/num/niche_types.rs', lines 18:24-18:28; this code is generated from a macro invocation at: '/rustc/library/core/src/num/niche_types.rs', lines 117:0-142:1
    Name pattern: [core::marker::Copy<core::num::niche_types::NonZeroU32Inner>] -/
@[reducible, rust_trait_impl
  "core::marker::Copy<core::num::niche_types::NonZeroU32Inner>"]
def core.num.niche_types.NonZeroU32Inner.Insts.CoreMarkerCopy :
  core.marker.Copy core.num.niche_types.NonZeroU32Inner := {
  cloneInst := core.num.niche_types.NonZeroU32Inner.Insts.CoreCloneClone
}

/-- Trait declaration: [core::num::nonzero::ZeroablePrimitive]
    Source: '/rustc/library/core/src/num/nonzero.rs', lines 34:0-34:59
    Name pattern: [core::num::nonzero::ZeroablePrimitive]
    Visibility: public -/
@[rust_trait "core::num::nonzero::ZeroablePrimitive"
  (parentClauses := ["markerCopyInst", "innerCopyInst"])]
structure core.num.nonzero.ZeroablePrimitive (Self : Type _) (Self_NonZeroInner
  : Type _) where
  markerCopyInst : core.marker.Copy Self
  innerCopyInst : core.marker.Copy Self_NonZeroInner

/-- Trait implementation: [core::num::nonzero::{impl core::num::nonzero::ZeroablePrimitive<core::num::niche_types::NonZeroU32Inner> for u32}]
    Source: '/rustc/library/core/src/num/nonzero.rs', lines 47:12-47:56; this code is generated from a macro invocation at: '/rustc/library/core/src/num/nonzero.rs', lines 54:0-68:1
    Name pattern: [core::num::nonzero::ZeroablePrimitive<u32, core::num::niche_types::NonZeroU32Inner>] -/
@[reducible, rust_trait_impl
  "core::num::nonzero::ZeroablePrimitive<u32, core::num::niche_types::NonZeroU32Inner>"]
def U32.Insts.CoreNumNonzeroZeroablePrimitiveNonZeroU32Inner :
  core.num.nonzero.ZeroablePrimitive Std.U32
  core.num.niche_types.NonZeroU32Inner := {
  markerCopyInst := core.marker.CopyU32
  innerCopyInst := core.num.niche_types.NonZeroU32Inner.Insts.CoreMarkerCopy
}

/-- [core::num::nonzero::NonZero]
    Source: '/rustc/library/core/src/num/nonzero.rs', lines 112:0-112:40
    Name pattern: [core::num::nonzero::NonZero]
    Visibility: public -/
@[rust_type "core::num::nonzero::NonZero"]
abbrev core.num.nonzero.NonZero (_ _ : Type) := core.num.niche_types.NonZeroU32Inner

/-- [core::num::nonzero::{core::num::nonzero::NonZero<T, Clause0_NonZeroInner>}::get]:
    Source: '/rustc/library/core/src/num/nonzero.rs', lines 614:4-614:31
    Name pattern: [core::num::nonzero::{core::num::nonzero::NonZero<@T, @Clause0_NonZeroInner>}::get]
    Visibility: public -/
@[rust_fun
  "core::num::nonzero::{core::num::nonzero::NonZero<@T, @Clause0_NonZeroInner>}::get"]
def core.num.nonzero.NonZero.get
  (_ : core.num.nonzero.ZeroablePrimitive Std.U32 core.num.niche_types.NonZeroU32Inner)
  (x : core.num.niche_types.NonZeroU32Inner) : Result Std.U32 := ok x.val

/-- [core::ops::range::{core::ops::range::Range<Idx>}::contains]:
    Source: '/rustc/library/core/src/ops/range.rs', lines 126:4-129:44
    Name pattern: [core::ops::range::{core::ops::range::Range<@Idx>}::contains]
    Visibility: public -/
@[rust_fun "core::ops::range::{core::ops::range::Range<@Idx>}::contains"]
def core.ops.range.Range.contains
  {Idx U : Type} (_ : core.cmp.PartialOrd Idx Idx)
  (left : core.cmp.PartialOrd Idx U) (right : core.cmp.PartialOrd U Idx)
  (r : core.ops.range.Range Idx) (x : U) : Result Bool := do
  let lower ← left.le r.start x
  if lower then right.lt x r.«end» else ok false

/-- [nv_rs_core::channels::EncodeError]
    Source: 'src/nvidia/src/channels.rs', lines 12:0-18:1
    Visibility: public -/
@[discriminant isize]
inductive channels.EncodeError where
| Unaligned : channels.EncodeError
| Empty : channels.EncodeError
| LengthOverflow : channels.EncodeError
| AddressOverflow : channels.EncodeError
| SegmentMismatch : channels.EncodeError

/-- [nv_rs_core::channels::MethodMode]
    Source: 'src/nvidia/src/channels.rs', lines 72:0-76:1
    Visibility: public -/
@[discriminant isize]
inductive channels.MethodMode where
| Increment : channels.MethodMode
| NonIncrement : channels.MethodMode
| IncrementOnce : channels.MethodMode

/-- [nv_rs_core::channels::method_header]:
    Source: 'src/nvidia/src/channels.rs', lines 78:0-102:1
    Visibility: public -/
def channels.method_header
  (mode : channels.MethodMode) (method : Std.U32) (subchannel : Std.U8)
  (count : Std.U16) :
  Result (core.result.Result Std.U32 channels.EncodeError)
  := do
  let i ← lift (method &&& 3#u32)
  if i != 0#u32
  then ok (core.result.Result.Err channels.EncodeError.Unaligned)
  else
    let i1 ← method >>> 2#i32
    if i1 > 4095#u32
    then ok (core.result.Result.Err channels.EncodeError.AddressOverflow)
    else
      if subchannel > 7#u8
      then ok (core.result.Result.Err channels.EncodeError.AddressOverflow)
      else
        if count = 0#u16
        then ok (core.result.Result.Err channels.EncodeError.Empty)
        else
          if count > 8191#u16
          then ok (core.result.Result.Err channels.EncodeError.LengthOverflow)
          else
            let opcode ←
              match mode with
              | channels.MethodMode.Increment => ok 1#u32
              | channels.MethodMode.NonIncrement => ok 3#u32
              | channels.MethodMode.IncrementOnce => ok 5#u32
            let i2 ← opcode <<< 29#i32
            let i3 ← lift (core.convert.num.FromU32U16.from count)
            let i4 ← i3 <<< 16#i32
            let i5 ← lift (i2 ||| i4)
            let i6 ← lift (core.convert.num.FromU32U8.from subchannel)
            let i7 ← i6 <<< 13#i32
            let i8 ← lift (i5 ||| i7)
            let i9 ← lift (i8 ||| i1)
            ok (core.result.Result.Ok i9)

/-- [nv_rs_core::compute::gv100::CODE]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 9:0-9:69
    Visibility: public -/
@[global_simps, irreducible]
def compute.gv100.CODE : Array Std.U8 256#usize :=
  Array.make 256#usize [
    2#u8, 122#u8, 1#u8, 0#u8, 0#u8, 10#u8, 0#u8, 0#u8, 0#u8, 15#u8, 0#u8, 0#u8,
    0#u8, 196#u8, 15#u8, 0#u8, 137#u8, 243#u8, 255#u8, 255#u8, 255#u8, 0#u8,
    0#u8, 0#u8, 255#u8, 0#u8, 14#u8, 0#u8, 0#u8, 226#u8, 15#u8, 0#u8, 25#u8,
    121#u8, 2#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 37#u8, 0#u8, 0#u8, 0#u8,
    40#u8, 14#u8, 0#u8, 25#u8, 121#u8, 3#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8,
    0#u8, 33#u8, 0#u8, 0#u8, 0#u8, 36#u8, 14#u8, 0#u8, 36#u8, 122#u8, 2#u8,
    2#u8, 0#u8, 0#u8, 0#u8, 0#u8, 3#u8, 2#u8, 142#u8, 7#u8, 0#u8, 202#u8,
    31#u8, 0#u8, 12#u8, 122#u8, 0#u8, 2#u8, 0#u8, 91#u8, 0#u8, 0#u8, 112#u8,
    96#u8, 240#u8, 3#u8, 0#u8, 216#u8, 15#u8, 0#u8, 77#u8, 9#u8, 0#u8, 0#u8,
    0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 128#u8, 3#u8, 0#u8, 234#u8, 15#u8,
    0#u8, 36#u8, 120#u8, 0#u8, 2#u8, 185#u8, 121#u8, 55#u8, 158#u8, 255#u8,
    2#u8, 142#u8, 7#u8, 0#u8, 226#u8, 15#u8, 0#u8, 2#u8, 120#u8, 3#u8, 0#u8,
    4#u8, 0#u8, 0#u8, 0#u8, 0#u8, 15#u8, 0#u8, 0#u8, 0#u8, 200#u8, 15#u8, 0#u8,
    18#u8, 122#u8, 5#u8, 0#u8, 0#u8, 90#u8, 0#u8, 0#u8, 255#u8, 60#u8, 142#u8,
    7#u8, 0#u8, 226#u8, 15#u8, 0#u8, 37#u8, 118#u8, 2#u8, 2#u8, 0#u8, 88#u8,
    0#u8, 0#u8, 3#u8, 0#u8, 142#u8, 7#u8, 0#u8, 208#u8, 15#u8, 0#u8, 134#u8,
    115#u8, 0#u8, 2#u8, 5#u8, 0#u8, 0#u8, 0#u8, 0#u8, 233#u8, 16#u8, 0#u8,
    0#u8, 226#u8, 15#u8, 0#u8, 77#u8, 121#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8,
    0#u8, 0#u8, 0#u8, 128#u8, 3#u8, 0#u8, 234#u8, 15#u8, 0#u8, 71#u8, 121#u8,
    0#u8, 0#u8, 240#u8, 255#u8, 255#u8, 255#u8, 255#u8, 255#u8, 131#u8, 3#u8,
    0#u8, 192#u8, 15#u8, 0#u8, 24#u8, 121#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8,
    0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 192#u8, 15#u8, 0#u8, 24#u8, 121#u8,
    0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 0#u8, 192#u8,
    15#u8, 0#u8
    ]

/-- [nv_rs_core::compute::gv100::QMD_WORDS]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 10:0-10:32
    Visibility: public -/
@[global_simps, irreducible]
def compute.gv100.QMD_WORDS : Std.Usize := 64#usize

/-- [nv_rs_core::compute::gv100::CONSTANT_WORDS]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 11:0-11:37
    Visibility: public -/
@[global_simps, irreducible]
def compute.gv100.CONSTANT_WORDS : Std.Usize := 92#usize

/-- [nv_rs_core::compute::gv100::PUSH_WORDS]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 12:0-12:33
    Visibility: public -/
@[global_simps, irreducible]
def compute.gv100.PUSH_WORDS : Std.Usize := 12#usize

/-- [nv_rs_core::compute::gv100::OUTPUT_WORDS]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 13:0-13:35
    Visibility: public -/
@[global_simps, irreducible]
def compute.gv100.OUTPUT_WORDS : Std.Usize := 64#usize

/-- [nv_rs_core::compute::gv100::Bindings]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 16:0-22:1
    Visibility: public -/
structure compute.gv100.Bindings where
  code : Std.U64
  constants : Std.U64
  output : Std.U64
  qmd : Std.U64
  completion : Std.U64

/-- [nv_rs_core::compute::gv100::{impl core::clone::Clone for nv_rs_core::compute::gv100::Bindings}::clone]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:9-15:14
    Visibility: public -/
def compute.gv100.Bindings.Insts.CoreCloneClone.clone
  (self : compute.gv100.Bindings) : Result compute.gv100.Bindings := do
  ok self

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::clone::Clone for nv_rs_core::compute::gv100::Bindings}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:9-15:14 -/
@[reducible]
def compute.gv100.Bindings.Insts.CoreCloneClone : core.clone.Clone
  compute.gv100.Bindings := {
  clone := compute.gv100.Bindings.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::marker::Copy for nv_rs_core::compute::gv100::Bindings}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:16-15:20 -/
@[reducible]
def compute.gv100.Bindings.Insts.CoreMarkerCopy : core.marker.Copy
  compute.gv100.Bindings := {
  cloneInst := compute.gv100.Bindings.Insts.CoreCloneClone
}

/-- [nv_rs_core::compute::gv100::{impl core::fmt::Debug for nv_rs_core::compute::gv100::Bindings}::fmt]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:22-15:27
    Visibility: public -/
def compute.gv100.Bindings.Insts.CoreFmtDebug.fmt
  (self : compute.gv100.Bindings) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn := Dyn.mk _ core.fmt.DebugU64 self.code
  let dyn1 := Dyn.mk _ core.fmt.DebugU64 self.constants
  let dyn2 := Dyn.mk _ core.fmt.DebugU64 self.output
  let dyn3 := Dyn.mk _ core.fmt.DebugU64 self.qmd
  let dyn4 := Dyn.mk _ (core.fmt.DebugShared core.fmt.DebugU64) self.completion
  core.fmt.Formatter.debug_struct_field5_finish f (toStr
    "Bindings code constants output qmd completion") dyn dyn1 dyn2 dyn3 dyn4

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::fmt::Debug for nv_rs_core::compute::gv100::Bindings}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:22-15:27 -/
@[reducible]
def compute.gv100.Bindings.Insts.CoreFmtDebug : core.fmt.Debug
  compute.gv100.Bindings := {
  fmt := compute.gv100.Bindings.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_core::compute::gv100::{impl core::cmp::PartialEq<nv_rs_core::compute::gv100::Bindings> for nv_rs_core::compute::gv100::Bindings}::eq]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:29-15:38
    Visibility: public -/
def compute.gv100.Bindings.Insts.CoreCmpPartialEqBindings.eq
  (self : compute.gv100.Bindings) (other : compute.gv100.Bindings) :
  Result Bool
  := do
  if self.code = other.code
  then
    if self.constants = other.constants
    then
      if self.output = other.output
      then
        if self.qmd = other.qmd
        then ok (self.completion = other.completion)
        else ok false
      else ok false
    else ok false
  else ok false

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::cmp::PartialEq<nv_rs_core::compute::gv100::Bindings> for nv_rs_core::compute::gv100::Bindings}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:29-15:38 -/
@[reducible]
def compute.gv100.Bindings.Insts.CoreCmpPartialEqBindings : core.cmp.PartialEq
  compute.gv100.Bindings compute.gv100.Bindings := {
  eq := compute.gv100.Bindings.Insts.CoreCmpPartialEqBindings.eq
}

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::marker::StructuralPartialEq for nv_rs_core::compute::gv100::Bindings}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:29-15:38 -/
@[reducible]
def compute.gv100.Bindings.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq compute.gv100.Bindings := {
}

/-- [nv_rs_core::compute::gv100::{impl core::cmp::Eq for nv_rs_core::compute::gv100::Bindings}::assert_fields_are_eq]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:40-15:42
    Visibility: public -/
def compute.gv100.Bindings.Insts.CoreCmpEq.assert_fields_are_eq
  (self : compute.gv100.Bindings) : Result Unit := do
  ok ()

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::cmp::Eq for nv_rs_core::compute::gv100::Bindings}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 15:40-15:42 -/
@[reducible]
def compute.gv100.Bindings.Insts.CoreCmpEq : core.cmp.Eq compute.gv100.Bindings
  := {
  partialEqInst := compute.gv100.Bindings.Insts.CoreCmpPartialEqBindings
  assert_fields_are_eq :=
    compute.gv100.Bindings.Insts.CoreCmpEq.assert_fields_are_eq
}

/-- [nv_rs_core::compute::gv100::Error]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 24:0-29:1
    Visibility: public -/
@[discriminant isize]
inductive compute.gv100.Error where
| Alignment : compute.gv100.Error
| AddressWidth : compute.gv100.Error
| AliasedPages : compute.gv100.Error
| ShaderWindow : compute.gv100.Error

/-- [nv_rs_core::compute::gv100::{impl core::clone::Clone for nv_rs_core::compute::gv100::Error}::clone]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:9-23:14
    Visibility: public -/
def compute.gv100.Error.Insts.CoreCloneClone.clone
  (self : compute.gv100.Error) : Result compute.gv100.Error := do
  ok self

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::clone::Clone for nv_rs_core::compute::gv100::Error}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:9-23:14 -/
@[reducible]
def compute.gv100.Error.Insts.CoreCloneClone : core.clone.Clone
  compute.gv100.Error := {
  clone := compute.gv100.Error.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::marker::Copy for nv_rs_core::compute::gv100::Error}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:16-23:20 -/
@[reducible]
def compute.gv100.Error.Insts.CoreMarkerCopy : core.marker.Copy
  compute.gv100.Error := {
  cloneInst := compute.gv100.Error.Insts.CoreCloneClone
}

/-- [nv_rs_core::compute::gv100::{impl core::fmt::Debug for nv_rs_core::compute::gv100::Error}::fmt]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:22-23:27
    Visibility: public -/
def compute.gv100.Error.Insts.CoreFmtDebug.fmt
  (self : compute.gv100.Error) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  match self with
  | compute.gv100.Error.Alignment =>
    core.fmt.Formatter.write_str f (toStr "Alignment")
  | compute.gv100.Error.AddressWidth =>
    core.fmt.Formatter.write_str f (toStr "AddressWidth")
  | compute.gv100.Error.AliasedPages =>
    core.fmt.Formatter.write_str f (toStr "AliasedPages")
  | compute.gv100.Error.ShaderWindow =>
    core.fmt.Formatter.write_str f (toStr "ShaderWindow")

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::fmt::Debug for nv_rs_core::compute::gv100::Error}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:22-23:27 -/
@[reducible]
def compute.gv100.Error.Insts.CoreFmtDebug : core.fmt.Debug compute.gv100.Error
  := {
  fmt := compute.gv100.Error.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_core::compute::gv100::{impl core::cmp::PartialEq<nv_rs_core::compute::gv100::Error> for nv_rs_core::compute::gv100::Error}::eq]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:29-23:38
    Visibility: public -/
def compute.gv100.Error.Insts.CoreCmpPartialEqError.eq
  (self : compute.gv100.Error) (other : compute.gv100.Error) :
  Result Bool
  := do
  let self1 := read_discriminant self
  let other1 := read_discriminant other
  ok (self1 = other1)

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::cmp::PartialEq<nv_rs_core::compute::gv100::Error> for nv_rs_core::compute::gv100::Error}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:29-23:38 -/
@[reducible]
def compute.gv100.Error.Insts.CoreCmpPartialEqError : core.cmp.PartialEq
  compute.gv100.Error compute.gv100.Error := {
  eq := compute.gv100.Error.Insts.CoreCmpPartialEqError.eq
}

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::marker::StructuralPartialEq for nv_rs_core::compute::gv100::Error}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:29-23:38 -/
@[reducible]
def compute.gv100.Error.Insts.CoreMarkerStructuralPartialEq :
  core.marker.StructuralPartialEq compute.gv100.Error := {
}

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::cmp::Eq for nv_rs_core::compute::gv100::Error}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 23:40-23:42 -/
@[reducible]
impl_def compute.gv100.Error.Insts.CoreCmpEq : core.cmp.Eq compute.gv100.Error
  := {
  partialEqInst := compute.gv100.Error.Insts.CoreCmpPartialEqError
  assert_fields_are_eq := core.cmp.Eq.assert_fields_are_eq.default
    compute.gv100.Error.Insts.CoreCmpEq
}

/-- [nv_rs_core::compute::gv100::Validated]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 32:0-32:31
    Visibility: public -/
@[reducible]
def compute.gv100.Validated := compute.gv100.Bindings

/-- [nv_rs_core::compute::gv100::{impl core::clone::Clone for nv_rs_core::compute::gv100::Validated}::clone]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 31:9-31:14
    Visibility: public -/
def compute.gv100.Validated.Insts.CoreCloneClone.clone
  (self : compute.gv100.Validated) : Result compute.gv100.Validated := do
  ok self

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::clone::Clone for nv_rs_core::compute::gv100::Validated}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 31:9-31:14 -/
@[reducible]
def compute.gv100.Validated.Insts.CoreCloneClone : core.clone.Clone
  compute.gv100.Validated := {
  clone := compute.gv100.Validated.Insts.CoreCloneClone.clone
}

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::marker::Copy for nv_rs_core::compute::gv100::Validated}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 31:16-31:20 -/
@[reducible]
def compute.gv100.Validated.Insts.CoreMarkerCopy : core.marker.Copy
  compute.gv100.Validated := {
  cloneInst := compute.gv100.Validated.Insts.CoreCloneClone
}

/-- [nv_rs_core::compute::gv100::{impl core::fmt::Debug for nv_rs_core::compute::gv100::Validated}::fmt]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 31:22-31:27
    Visibility: public -/
def compute.gv100.Validated.Insts.CoreFmtDebug.fmt
  (self : compute.gv100.Validated) (f : core.fmt.Formatter) :
  Result ((core.result.Result Unit core.fmt.Error) × core.fmt.Formatter)
  := do
  let dyn :=
    Dyn.mk _ (core.fmt.DebugShared compute.gv100.Bindings.Insts.CoreFmtDebug)
      self
  core.fmt.Formatter.debug_struct_field1_finish f (toStr "Validated") dyn

/-- Trait implementation: [nv_rs_core::compute::gv100::{impl core::fmt::Debug for nv_rs_core::compute::gv100::Validated}]
    Source: 'src/nvidia/src/compute/gv100.rs', lines 31:22-31:27 -/
@[reducible]
def compute.gv100.Validated.Insts.CoreFmtDebug : core.fmt.Debug
  compute.gv100.Validated := {
  fmt := compute.gv100.Validated.Insts.CoreFmtDebug.fmt
}

/-- [nv_rs_core::compute::gv100::{nv_rs_core::compute::gv100::Bindings}::validate]: loop body 0:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 44:8-62:5
    Visibility: public -/
@[rust_loop_body]
def compute.gv100.Bindings.validate_loop.body
  (i : Std.U64) (i1 : Std.U64) (i2 : Std.U64) (i3 : Std.U64) (i4 : Std.U64)
  (pages : Array Std.U64 5#usize)
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter
  Std.U64)) :
  Result (ControlFlow (core.iter.adapters.enumerate.Enumerate
    (core.slice.iter.Iter Std.U64)) (core.result.Result compute.gv100.Validated
    compute.gv100.Error))
  := do
  let (o, iter1) ←
    core.iter.adapters.enumerate.IteratorEnumerate.next
      (core.iter.traits.iterator.IteratorSliceIter Std.U64) iter
  match o with
  | none =>
    let i5 ← 1#u64 <<< 40#i32
    if i3 >= i5
    then ok (done (core.result.Result.Err compute.gv100.Error.AddressWidth))
    else
      if i4 >= i5
      then ok (done (core.result.Result.Err compute.gv100.Error.AddressWidth))
      else
        ok (done (core.result.Result.Ok
          {
            code := i,
            constants := i1,
            output := i2,
            qmd := i3,
            completion := i4
          }))
  | some p =>
    let (index, page) := p
    if page = 0#u64
    then ok (done (core.result.Result.Err compute.gv100.Error.Alignment))
    else
      let i5 ← lift (page &&& 4095#u64)
      if i5 != 0#u64
      then ok (done (core.result.Result.Err compute.gv100.Error.Alignment))
      else
        let i6 ← 1#u64 <<< 49#i32
        if page >= i6
        then
          ok (done (core.result.Result.Err compute.gv100.Error.AddressWidth))
        else
          let b ←
            core.ops.range.Range.contains core.cmp.PartialOrdU64
              core.cmp.PartialOrdU64 core.cmp.PartialOrdU64
              { start := 4261412864#u64, «end» := 4294967296#u64 } page
          if b
          then
            ok (done (core.result.Result.Err compute.gv100.Error.ShaderWindow))
          else
            let s ←
              core.array.Array.index (core.ops.index.IndexSlice
                (core.slice.index.SliceIndexRangeToUsizeSlice Std.U64)) pages
                { «end» := index }
            let b1 ← core.slice.Slice.contains core.cmp.PartialEqU64 s page
            if b1
            then
              ok (done (core.result.Result.Err
                compute.gv100.Error.AliasedPages))
            else ok (cont iter1)

/-- [nv_rs_core::compute::gv100::{nv_rs_core::compute::gv100::Bindings}::validate]: loop 0:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 44:8-62:5
    Visibility: public -/
@[rust_loop]
def compute.gv100.Bindings.validate_loop
  (iter : core.iter.adapters.enumerate.Enumerate (core.slice.iter.Iter
  Std.U64)) (i : Std.U64) (i1 : Std.U64) (i2 : Std.U64) (i3 : Std.U64)
  (i4 : Std.U64) (pages : Array Std.U64 5#usize) :
  Result (core.result.Result compute.gv100.Validated compute.gv100.Error)
  := do
  loop
    (fun iter1 => compute.gv100.Bindings.validate_loop.body i i1 i2 i3 i4 pages
      iter1)
    iter

/-- [nv_rs_core::compute::gv100::{nv_rs_core::compute::gv100::Bindings}::validate]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 36:4-62:5
    Visibility: public -/
def compute.gv100.Bindings.validate
  (self : compute.gv100.Bindings) :
  Result (core.result.Result compute.gv100.Validated compute.gv100.Error)
  := do
  let s ←
    lift (Array.to_slice
      (Array.make 5#usize [
        self.code, self.constants, self.output, self.qmd, self.completion
        ]))
  let i ← core.slice.Slice.iter s
  let iter ←
    core.iter.traits.iterator.Iterator.enumerate.trait_default
      (core.iter.traits.iterator.IteratorSliceIter Std.U64) i
  compute.gv100.Bindings.validate_loop iter self.code self.constants
    self.output self.qmd self.completion
    (Array.make 5#usize [
      self.code, self.constants, self.output, self.qmd, self.completion
      ])

/-- [nv_rs_core::compute::gv100::field]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 64:0-70:1 -/
def compute.gv100.field
  (words : Array Std.U32 64#usize) (low : Std.U16) (width : Std.U8)
  (value : Std.U32) :
  Result (Array Std.U32 64#usize)
  := do
  let i ← low / 32#u16
  let index ← lift (core.convert.num.FromUsizeU16.from i)
  let i1 ← low % 32#u16
  let shift ← lift (core.convert.num.FromU32U16.from i1)
  let i2 ← lift (core.convert.num.FromU32U8.from width)
  let i3 ← 32#u32 - i2
  let mask ← core.num.U32.MAX >>> i3
  let i4 ← lift (core.convert.num.FromU32U8.from width)
  let i5 ← shift + i4
  massert (i5 <= 32#u32)
  let i6 ← lift (~~~ mask)
  let i7 ← lift (value &&& i6)
  massert (i7 = 0#u32)
  let i8 ← Array.index_usize words index
  let i9 ← mask <<< shift
  let i10 ← lift (~~~ i9)
  let i11 ← lift (i8 &&& i10)
  let i12 ← value <<< shift
  let i13 ← lift (i11 ||| i12)
  Array.update words index i13

/-- [nv_rs_core::compute::gv100::write_qmd]: loop body 0:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 79:4-81:5
    Visibility: public -/
@[rust_loop_body]
def compute.gv100.write_qmd_loop0.body
  (iter : core.slice.iter.IterMut Std.U32)
  (back : core.slice.iter.IterMut Std.U32 → core.slice.iter.IterMut Std.U32)
  :
  Result (ControlFlow ((core.slice.iter.IterMut Std.U32) ×
    (core.slice.iter.IterMut Std.U32 → core.slice.iter.IterMut Std.U32))
    (core.slice.iter.IterMut Std.U32))
  := do
  let (o, iter1, next_back) ← core.slice.iter.IteratorIterMut.next iter
  match o with
  | none => ok (done (let im := next_back iter1 none
                      back im))
  | some _ =>
    let word ← core.hint.black_box 0#u32
    ok (cont (iter1, fun im => let im1 := next_back im (some word)
                               back im1))

/-- [nv_rs_core::compute::gv100::write_qmd]: loop 0:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 79:4-81:5
    Visibility: public -/
@[rust_loop]
def compute.gv100.write_qmd_loop0
  (iter : core.slice.iter.IterMut Std.U32)
  (back : core.slice.iter.IterMut Std.U32 → core.slice.iter.IterMut Std.U32)
  :
  Result (core.slice.iter.IterMut Std.U32)
  := do
  loop
    (fun (iter1, back1) => compute.gv100.write_qmd_loop0.body iter1 back1)
    (iter, back)

/-- [nv_rs_core::compute::gv100::write_qmd]: loop body 1:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 82:4-84:5
    Visibility: public -/
@[rust_loop_body]
def compute.gv100.write_qmd_loop1.body
  (iter : core.array.iter.IntoIter Std.U16 10#usize)
  (words : Array Std.U32 64#usize) :
  Result (ControlFlow ((core.array.iter.IntoIter Std.U16 10#usize) × (Array
    Std.U32 64#usize)) (Array Std.U32 64#usize))
  := do
  let (o, iter1) ←
    core.array.iter.IntoIter.Insts.CoreIterTraitsIteratorIterator.next iter
  match o with
  | none => ok (done words)
  | some bit =>
    let words1 ← compute.gv100.field words bit 1#u8 1#u32
    ok (cont (iter1, words1))

/-- [nv_rs_core::compute::gv100::write_qmd]: loop 1:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 82:4-84:5
    Visibility: public -/
@[rust_loop]
def compute.gv100.write_qmd_loop1
  (iter : core.array.iter.IntoIter Std.U16 10#usize)
  (words : Array Std.U32 64#usize) :
  Result (Array Std.U32 64#usize)
  := do
  loop
    (fun (iter1, words1) => compute.gv100.write_qmd_loop1.body iter1 words1)
    (iter, words)

/-- [nv_rs_core::compute::gv100::write_qmd]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 77:0-109:1
    Visibility: public -/
def compute.gv100.write_qmd
  (words : Array Std.U32 64#usize) (binding : compute.gv100.Validated)
  (payload : core.num.nonzero.NonZero Std.U32
  core.num.niche_types.NonZeroU32Inner) :
  Result (Array Std.U32 64#usize)
  := do
  let (s, to_slice_mut_back) ← lift (Array.to_slice_mut words)
  let (iter, iter_mut_back) ← core.slice.Slice.iter_mut s
  let back ← compute.gv100.write_qmd_loop0 iter (fun im => im)
  let iter1 ←
    Array.Insts.CoreIterTraitsCollectIntoIteratorTIntoIter.into_iter
      (Array.make 10#usize [
        134#u16, 138#u16, 186#u16, 187#u16, 188#u16, 189#u16, 190#u16, 191#u16,
        366#u16, 378#u16
        ])
  let s1 := iter_mut_back back
  let a := to_slice_mut_back s1
  let words1 ← compute.gv100.write_qmd_loop1 iter1 a
  let words2 ← compute.gv100.field words1 368#u16 2#u8 1#u32
  let words3 ← compute.gv100.field words2 384#u16 32#u8 1#u32
  let words4 ← compute.gv100.field words3 416#u16 16#u8 1#u32
  let words5 ← compute.gv100.field words4 448#u16 16#u8 1#u32
  let words6 ← compute.gv100.field words5 562#u16 7#u8 3#u32
  let words7 ← compute.gv100.field words6 569#u16 7#u8 25#u32
  let words8 ← compute.gv100.field words7 576#u16 4#u8 2#u32
  let words9 ← compute.gv100.field words8 580#u16 4#u8 2#u32
  let i ← lift (UScalar.cast .U32 compute.gv100.OUTPUT_WORDS)
  let words10 ← compute.gv100.field words9 592#u16 16#u8 i
  let words11 ← compute.gv100.field words10 608#u16 16#u8 1#u32
  let words12 ← compute.gv100.field words11 624#u16 16#u8 1#u32
  let words13 ← compute.gv100.field words12 640#u16 1#u8 1#u32
  let words14 ← compute.gv100.field words13 648#u16 9#u8 8#u32
  let words15 ← compute.gv100.field words14 657#u16 7#u8 3#u32
  let i1 ← lift (UScalar.cast .U32 binding.completion)
  let words16 ← compute.gv100.field words15 736#u16 32#u8 i1
  let i2 ← binding.completion >>> 32#i32
  let i3 ← lift (UScalar.cast .U32 i2)
  let words17 ← compute.gv100.field words16 768#u16 8#u8 i3
  let words18 ← compute.gv100.field words17 799#u16 1#u8 1#u32
  let i4 ←
    core.num.nonzero.NonZero.get
      U32.Insts.CoreNumNonzeroZeroablePrimitiveNonZeroU32Inner payload
  let words19 ← compute.gv100.field words18 800#u16 32#u8 i4
  let i5 ← lift (UScalar.cast .U32 binding.constants)
  let words20 ← compute.gv100.field words19 1024#u16 32#u8 i5
  let i6 ← binding.constants >>> 32#i32
  let i7 ← lift (UScalar.cast .U32 i6)
  let words21 ← compute.gv100.field words20 1056#u16 17#u8 i7
  let words22 ← compute.gv100.field words21 1074#u16 1#u8 1#u32
  let i8 ← compute.gv100.CONSTANT_WORDS * 4#usize
  let i9 ← i8 / 16#usize
  let i10 ← lift (UScalar.cast .U32 i9)
  let words23 ← compute.gv100.field words22 1075#u16 13#u8 i10
  let i11 ← lift (UScalar.cast .U32 binding.code)
  let words24 ← compute.gv100.field words23 1536#u16 32#u8 i11
  let i12 ← binding.code >>> 32#i32
  let i13 ← lift (UScalar.cast .U32 i12)
  compute.gv100.field words24 1568#u16 17#u8 i13

/-- [nv_rs_core::compute::gv100::write_constants]: loop body 0:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 115:4-117:5
    Visibility: public -/
@[rust_loop_body]
def compute.gv100.write_constants_loop.body
  (iter : core.slice.iter.IterMut Std.U32)
  (back : core.slice.iter.IterMut Std.U32 → core.slice.iter.IterMut Std.U32)
  :
  Result (ControlFlow ((core.slice.iter.IterMut Std.U32) ×
    (core.slice.iter.IterMut Std.U32 → core.slice.iter.IterMut Std.U32))
    (core.slice.iter.IterMut Std.U32))
  := do
  let (o, iter1, next_back) ← core.slice.iter.IteratorIterMut.next iter
  match o with
  | none => ok (done (let im := next_back iter1 none
                      back im))
  | some _ =>
    let word ← core.hint.black_box 0#u32
    ok (cont (iter1, fun im => let im1 := next_back im (some word)
                               back im1))

/-- [nv_rs_core::compute::gv100::write_constants]: loop 0:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 115:4-117:5
    Visibility: public -/
@[rust_loop]
def compute.gv100.write_constants_loop
  (iter : core.slice.iter.IterMut Std.U32)
  (back : core.slice.iter.IterMut Std.U32 → core.slice.iter.IterMut Std.U32)
  :
  Result (core.slice.iter.IterMut Std.U32)
  := do
  loop
    (fun (iter1, back1) => compute.gv100.write_constants_loop.body iter1 back1)
    (iter, back)

/-- [nv_rs_core::compute::gv100::write_constants]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 114:0-125:1
    Visibility: public -/
def compute.gv100.write_constants
  (words : Array Std.U32 92#usize) (binding : compute.gv100.Validated)
  (seed : Std.U32) :
  Result (Array Std.U32 92#usize)
  := do
  let (s, to_slice_mut_back) ← lift (Array.to_slice_mut words)
  let (iter, iter_mut_back) ← core.slice.Slice.iter_mut s
  let back ← compute.gv100.write_constants_loop iter (fun im => im)
  let s1 := iter_mut_back back
  let words1 := to_slice_mut_back s1
  let i ← lift (UScalar.cast .U32 compute.gv100.OUTPUT_WORDS)
  let words2 ← Array.update words1 0#usize i
  let words3 ← Array.update words2 1#usize 1#u32
  let words4 ← Array.update words3 2#usize 1#u32
  let i1 ← 352#usize / 4#usize
  let i2 ← lift (UScalar.cast .U32 binding.output)
  let words5 ← Array.update words4 i1 i2
  let i3 ← binding.output >>> 32#i32
  let i4 ← 356#usize / 4#usize
  let i5 ← lift (UScalar.cast .U32 i3)
  let words6 ← Array.update words5 i4 i5
  let i6 ← 360#usize / 4#usize
  let words7 ← Array.update words6 i6 seed
  let i7 ← 364#usize / 4#usize
  let i8 ← lift (UScalar.cast .U32 compute.gv100.OUTPUT_WORDS)
  Array.update words7 i7 i8

/-- [nv_rs_core::compute::gv100::write_pushbuffer]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 130:0-153:1
    Visibility: public -/
def compute.gv100.write_pushbuffer
  (words : Array Std.U32 12#usize) (binding : compute.gv100.Validated)
  (subchannel : Std.U8) :
  Result ((core.result.Result Unit channels.EncodeError) × (Array Std.U32
    12#usize))
  := do
  let r ←
    channels.method_header channels.MethodMode.Increment 0#u32 subchannel 1#u16
  let cf ← core.result.Result.Insts.CoreOpsTry.branch r
  match cf with
  | core.ops.control_flow.ControlFlow.Continue val =>
    let r1 ←
      channels.method_header channels.MethodMode.Increment 672#u32 subchannel
        2#u16
    let cf1 ← core.result.Result.Insts.CoreOpsTry.branch r1
    match cf1 with
    | core.ops.control_flow.ControlFlow.Continue val1 =>
      let r2 ←
        channels.method_header channels.MethodMode.Increment 1968#u32
          subchannel 2#u16
      let cf2 ← core.result.Result.Insts.CoreOpsTry.branch r2
      match cf2 with
      | core.ops.control_flow.ControlFlow.Continue val2 =>
        let r3 ←
          channels.method_header channels.MethodMode.Increment 692#u32
            subchannel 1#u16
        let cf3 ← core.result.Result.Insts.CoreOpsTry.branch r3
        match cf3 with
        | core.ops.control_flow.ControlFlow.Continue val3 =>
          let r4 ←
            channels.method_header channels.MethodMode.Increment 700#u32
              subchannel 1#u16
          let cf4 ← core.result.Result.Insts.CoreOpsTry.branch r4
          match cf4 with
          | core.ops.control_flow.ControlFlow.Continue val4 =>
            let words1 ← Array.update words 0#usize val
            let words2 ← Array.update words1 1#usize 50112#u32
            let words3 ← Array.update words2 2#usize val1
            let words4 ← Array.update words3 3#usize 0#u32
            let words5 ← Array.update words4 4#usize 4261412864#u32
            let words6 ← Array.update words5 5#usize val2
            let words7 ← Array.update words6 6#usize 0#u32
            let words8 ← Array.update words7 7#usize 4278190080#u32
            let words9 ← Array.update words8 8#usize val3
            let i ← binding.qmd >>> 8#i32
            let i1 ← lift (UScalar.cast .U32 i)
            let words10 ← Array.update words9 9#usize i1
            let words11 ← Array.update words10 10#usize val4
            let words12 ← Array.update words11 11#usize 3#u32
            ok (core.result.Result.Ok (), words12)
          | core.ops.control_flow.ControlFlow.Break residual =>
            let r5 ←
              core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
                Unit (core.convert.FromSame channels.EncodeError) residual
            ok (r5, words)
        | core.ops.control_flow.ControlFlow.Break residual =>
          let r4 ←
            core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
              Unit (core.convert.FromSame channels.EncodeError) residual
          ok (r4, words)
      | core.ops.control_flow.ControlFlow.Break residual =>
        let r3 ←
          core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
            Unit (core.convert.FromSame channels.EncodeError) residual
        ok (r3, words)
    | core.ops.control_flow.ControlFlow.Break residual =>
      let r2 ←
        core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
          Unit (core.convert.FromSame channels.EncodeError) residual
      ok (r2, words)
  | core.ops.control_flow.ControlFlow.Break residual =>
    let r1 ←
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual
        Unit (core.convert.FromSame channels.EncodeError) residual
    ok (r1, words)

/-- [nv_rs_core::compute::gv100::expected_output]:
    Source: 'src/nvidia/src/compute/gv100.rs', lines 154:0-156:1
    Visibility: public -/
def compute.gv100.expected_output
  (seed : Std.U32) (index : Std.U32) : Result Std.U32 := do
  let i ← lift (core.num.U32.wrapping_mul index 2654435769#u32)
  ok (seed ^^^ i)

end nv_rs_core
