import Trusted.MirSemantics.CoreContracts
import Anneal.MirWp.Reflection

open Trusted.MirAst Trusted.MirSemantics

namespace Nvdriver.OkOr

/-- The Result discriminants and single-field payloads in the captured MIR. -/
def resultOf (o : Option Val) (e : Val) : Val :=
  match o with
  | some x => .adtVal 0 (.tuple [x])
  | none => .adtVal 1 (.tuple [e])

set_option maxHeartbeats 3200000
/-- For an integer option and a well-typed eager argument, the admitted
contract selects exactly the payload of Rust's two match arms. -/
theorem eager_result (m : MemoryState) (w : IntWidth) (s : Bool)
    (err : MirTy) (o : Option Val) (e : Val)
    (layout : AdtEnumLayout) (okLayout errLayout : StructLayout)
    (hErr : okOrErrorTy err = true)
    (hValid : tryPayloadValidV2 m err e = true)
    (hSome : ∀ x, o = some x → tryPayloadValidV2 m (.int w s) x = true) :
    execCoreContractOpInfallible m (.optionOkOr (.int w s) err)
        [(.option (.int w s), .optionVal o), (err, e)]
        (.adtEnum layout [.struct_ okLayout [.int w s], .struct_ errLayout [err]]) =
      .ok (resultOf o e, m) := by
  have hEq := Anneal.MirWp.mirTy_beq_refl err
  have hw : MirTy.beq (.int w s) (.int w s) = true := by
    cases w <;> cases s <;> rfl
  change execOptionOkOr m (.int w s) err (.int w s) err
    (.adtEnum layout [.struct_ okLayout [.int w s], .struct_ errLayout [err]]) o e = _
  cases o with
  | none =>
    simp [execOptionOkOr, adtResultShapeV2, hErr, hw, hEq, hValid, resultOf]
  | some x =>
    simp [execOptionOkOr, adtResultShapeV2, hErr, hw, hEq, hValid, hSome x rfl, resultOf]

/-- A successful option cannot hide an ill-typed eager error value. -/
theorem invalid_eager_error (m : MemoryState) (w : IntWidth) (s : Bool)
    (err : MirTy) (v e : Val)
    (layout : AdtEnumLayout) (okLayout errLayout : StructLayout)
    (hErr : okOrErrorTy err = true)
    (hBad : tryPayloadValidV2 m err e = false) :
    execCoreContractOpInfallible m (.optionOkOr (.int w s) err)
        [(.option (.int w s), .optionVal (some v)), (err, e)]
        (.adtEnum layout [.struct_ okLayout [.int w s], .struct_ errLayout [err]]) =
      .error .undefined := by
  have hEq := Anneal.MirWp.mirTy_beq_refl err
  have hw : MirTy.beq (.int w s) (.int w s) = true := by
    cases w <;> cases s <;> rfl
  change execOptionOkOr m (.int w s) err (.int w s) err
    (.adtEnum layout [.struct_ okLayout [.int w s], .struct_ errLayout [err]]) (some v) e = _
  simp [execOptionOkOr, adtResultShapeV2, hErr, hw, hEq, hBad]

#print axioms invalid_eager_error
#print axioms eager_result
end Nvdriver.OkOr
