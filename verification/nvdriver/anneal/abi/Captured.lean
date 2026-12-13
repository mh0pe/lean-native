-- Copyright 2026 The Fuchsia Authors
--
-- Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
-- <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
-- license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
-- This file may not be copied, modified, or distributed except according to
-- those terms.

module
prelude
public import Trusted.MirAst

@[expose] public section

namespace Captured

abbrev ty_0 : Trusted.MirAst.MirTy :=
  (Trusted.MirAst.MirTy.struct_ (Trusted.MirAst.StructLayout.mk 2560273905 24 3 [8]) [
    Trusted.MirAst.MirTy.unit
  ])

abbrev ty_1 : Trusted.MirAst.MirTy :=
  (Trusted.MirAst.MirTy.struct_ (Trusted.MirAst.StructLayout.mk 1178239079 16 3 [0, 8]) [
    (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.isize false),
    (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.isize false)
  ])

abbrev ty_2 : Trusted.MirAst.MirTy :=
  (Trusted.MirAst.MirTy.adtEnum {
    id := 399513907,
    size := 16,
    alignLog2 := 3,
    discrWidth := Trusted.MirAst.IntWidth.isize,
    discrSigned := true,
    discriminants := [0],
    tagOffset := 0,
    tagWidth := Trusted.MirAst.IntWidth.i8,
    tagSigned := false,
    tagValidStart := 0,
    tagValidEnd := 0,
    encoding := Trusted.MirAst.AdtTagEncoding.single
  } [
    ty_1
  ])

abbrev ty_3 : Trusted.MirAst.MirTy :=
  (Trusted.MirAst.MirTy.struct_ (Trusted.MirAst.StructLayout.mk 1929812711 24 3 [8]) [
    ty_2
  ])

abbrev ty_4 : Trusted.MirAst.MirTy :=
  (Trusted.MirAst.MirTy.adtEnum {
    id := 4233823844,
    size := 24,
    alignLog2 := 3,
    discrWidth := Trusted.MirAst.IntWidth.isize,
    discrSigned := true,
    discriminants := [0, 1],
    tagOffset := 0,
    tagWidth := Trusted.MirAst.IntWidth.i64,
    tagSigned := false,
    tagValidStart := 0,
    tagValidEnd := 1,
    encoding := Trusted.MirAst.AdtTagEncoding.direct
  } [
    ty_0,
    ty_3
  ])

def body_0 : Trusted.MirAst.Body :=
  {
    argumentCount := 2,
    isUnsafe := false,
    locals := [
      ty_4,
      (Trusted.MirAst.MirTy.ref Trusted.MirAst.Mutability.shared (Trusted.MirAst.MirTy.slice (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.i8 false))),
      (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.isize false),
      Trusted.MirAst.MirTy.bool,
      (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.isize false),
      (Trusted.MirAst.MirTy.ref Trusted.MirAst.Mutability.shared (Trusted.MirAst.MirTy.slice (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.i8 false))),
      (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.isize false),
      Trusted.MirAst.MirTy.unit,
      ty_2,
      (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.isize false),
      (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.isize false),
      (Trusted.MirAst.MirTy.ref Trusted.MirAst.Mutability.shared (Trusted.MirAst.MirTy.slice (Trusted.MirAst.MirTy.int Trusted.MirAst.IntWidth.i8 false)))
    ],
    basicBlocks := [
      ({
        statements := [
          (Trusted.MirAst.StatementKind.storageLive 3),
          (Trusted.MirAst.StatementKind.storageLive 4),
          (Trusted.MirAst.StatementKind.storageLive 5),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 5 []) (Trusted.MirAst.Rvalue.ref Trusted.MirAst.Mutability.shared (Trusted.MirAst.Place.mk 1 [Trusted.MirAst.ProjectionElem.deref])))
        ],
        terminator := (Trusted.MirAst.TerminatorKind.coreCall Trusted.MirAst.CoreCallOp.sliceLen [
            (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 5 []))
          ] (Trusted.MirAst.Place.mk 4 []) (some 1) Trusted.MirAst.UnwindAction.unreachable),
        cleanup := false
      } : Trusted.MirAst.BasicBlock),
      ({
        statements := [
          (Trusted.MirAst.StatementKind.storageDead 5),
          (Trusted.MirAst.StatementKind.storageLive 6),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 6 []) (Trusted.MirAst.Rvalue.use (Trusted.MirAst.Operand.copy (Trusted.MirAst.Place.mk 2 [])))),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 3 []) (Trusted.MirAst.Rvalue.binaryOp Trusted.MirAst.BinOp.eq (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 4 [])) (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 6 []))))
        ],
        terminator := (Trusted.MirAst.TerminatorKind.switchInt
          (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 3 []))
          (Trusted.MirAst.SwitchTargets.mk
            [
              ((BitVec.ofNat 128 0), 3)
            ]
            2)),
        cleanup := false
      } : Trusted.MirAst.BasicBlock),
      ({
        statements := [
          (Trusted.MirAst.StatementKind.storageDead 6),
          (Trusted.MirAst.StatementKind.storageDead 4),
          (Trusted.MirAst.StatementKind.storageLive 7),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 7 []) (Trusted.MirAst.Rvalue.aggregateTuple [])),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 0 []) (Trusted.MirAst.Rvalue.aggregateAdtEnum ty_4 0 [
            (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 7 []))
          ])),
          (Trusted.MirAst.StatementKind.storageDead 7)
        ],
        terminator := (Trusted.MirAst.TerminatorKind.goto 5),
        cleanup := false
      } : Trusted.MirAst.BasicBlock),
      ({
        statements := [
          (Trusted.MirAst.StatementKind.storageDead 6),
          (Trusted.MirAst.StatementKind.storageDead 4),
          (Trusted.MirAst.StatementKind.storageLive 8),
          (Trusted.MirAst.StatementKind.storageLive 9),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 9 []) (Trusted.MirAst.Rvalue.use (Trusted.MirAst.Operand.copy (Trusted.MirAst.Place.mk 2 [])))),
          (Trusted.MirAst.StatementKind.storageLive 10),
          (Trusted.MirAst.StatementKind.storageLive 11),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 11 []) (Trusted.MirAst.Rvalue.ref Trusted.MirAst.Mutability.shared (Trusted.MirAst.Place.mk 1 [Trusted.MirAst.ProjectionElem.deref])))
        ],
        terminator := (Trusted.MirAst.TerminatorKind.coreCall Trusted.MirAst.CoreCallOp.sliceLen [
            (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 11 []))
          ] (Trusted.MirAst.Place.mk 10 []) (some 4) Trusted.MirAst.UnwindAction.unreachable),
        cleanup := false
      } : Trusted.MirAst.BasicBlock),
      ({
        statements := [
          (Trusted.MirAst.StatementKind.storageDead 11),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 8 []) (Trusted.MirAst.Rvalue.aggregateAdtEnum ty_2 0 [
            (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 9 [])),
            (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 10 []))
          ])),
          (Trusted.MirAst.StatementKind.storageDead 10),
          (Trusted.MirAst.StatementKind.storageDead 9),
          (Trusted.MirAst.StatementKind.assign (Trusted.MirAst.Place.mk 0 []) (Trusted.MirAst.Rvalue.aggregateAdtEnum ty_4 1 [
            (Trusted.MirAst.Operand.move (Trusted.MirAst.Place.mk 8 []))
          ])),
          (Trusted.MirAst.StatementKind.storageDead 8)
        ],
        terminator := (Trusted.MirAst.TerminatorKind.goto 5),
        cleanup := false
      } : Trusted.MirAst.BasicBlock),
      ({
        statements := [
          (Trusted.MirAst.StatementKind.storageDead 3)
        ],
        terminator := Trusted.MirAst.TerminatorKind.return_,
        cleanup := false
      } : Trusted.MirAst.BasicBlock)
    ],
    identity := (Trusted.MirAst.stringAppend (_root_.String.ofList [(_root_.Char.ofNat 114), (_root_.Char.ofNat 117), (_root_.Char.ofNat 115), (_root_.Char.ofNat 116), (_root_.Char.ofNat 45), (_root_.Char.ofNat 112), (_root_.Char.ofNat 97), (_root_.Char.ofNat 116), (_root_.Char.ofNat 104), (_root_.Char.ofNat 45), (_root_.Char.ofNat 118), (_root_.Char.ofNat 49), (_root_.Char.ofNat 58), (_root_.Char.ofNat 58), (_root_.Char.ofNat 99), (_root_.Char.ofNat 104)])
      (_root_.String.ofList [(_root_.Char.ofNat 101), (_root_.Char.ofNat 99), (_root_.Char.ofNat 107)])),
    isExternal := false,
    abi := Trusted.MirAst.AbiKind.rust
  }

def program : Trusted.MirAst.Program :=
  {
    pointerWidthBits := 64,
    mirProfileVersion := 2,
    scope := Trusted.MirAst.VerificationScope.unit,
    entryDefId := 0,
    bodies := [body_0],
    overflowChecks := true,
    panicStrategy := Trusted.MirAst.PanicStrategy.abort,
    hasLocalPanicHandler := false
  }

end Captured

end
