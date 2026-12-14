import Channel
import Anneal.MirWp

open Trusted.MirAst Trusted.MirSemantics Anneal.MirWp
set_option maxHeartbeats 16000000
set_option maxRecDepth 32768

namespace Nvdriver.Channel

def word (w : IntWidth) (n : Nat) : Val :=
  .scalar ⟨w, false, BitVec.ofNat 128 n⟩

def host (fmt base : Nat) : Val :=
  .adtVal fmt (.tuple (if fmt = 2 then [word .i64 base] else []))

def failure (i : Nat) : Val :=
  .adtVal 1 (.tuple [.enumVal
    ⟨2034242467, .isize, true, .scalar .i8 false, [0, 1, 2, 3, 4]⟩ i])

def entry (n : Nat) : Val :=
  .adtVal 0 (.tuple [.tuple [word .i64 n]])

noncomputable def encodes (fmt base address bytes : Nat) (wait : Bool)
    (value : Val) : Prop :=
  execProgV2 (entryProgForBody Captured.program 6) 512
    {args := [host fmt base, word .i64 address, word .i32 bytes, .bool wait]}
    (fun result => result = .returned ⟨value, ⟨[]⟩⟩)

-- Generated cases from cases.rs
theorem unaligned : encodes 1 0 3 4 false (failure 0) := by rfl
#print axioms unaligned
theorem unaligned_size : encodes 0 0 4096 6 true (failure 0) := by rfl
#print axioms unaligned_size
theorem empty : encodes 0 0 4096 0 false (failure 1) := by rfl
#print axioms empty
theorem too_long : encodes 1 0 4096 8388608 false (failure 2) := by rfl
#print axioms too_long
theorem wraps : encodes 1 0 18446744073709551612 8 true (failure 3) := by rfl
#print axioms wraps
theorem crosses_window : encodes 0 0 1099511627772 8 true (failure 3) := by rfl
#print axioms crosses_window
theorem bad_base : encodes 2 1099511627777 1099511627776 4 true (failure 4) := by rfl
#print axioms bad_base
theorem wrong_segment : encodes 2 2199023255552 1099511627776 4 false (failure 4) := by rfl
#print axioms wrong_segment
theorem crosses_segment : encodes 2 1099511627776 2199023255548 8 true (failure 4) := by rfl
#print axioms crosses_segment
theorem turing : encodes 1 0 4096 4 false (entry 0x40000001000) := by rfl
#print axioms turing
theorem maxwell : encodes 0 0 4096 4 true (entry 0x8000050000001000) := by rfl
#print axioms maxwell
theorem max_count : encodes 1 0 0 8388604 true (entry 0xfffffc0000000000) := by rfl
#print axioms max_count
theorem last_word : encodes 1 0 1099511627772 4 false (entry 0x4fffffffffc) := by rfl
#print axioms last_word
theorem hopper : encodes 2 7696581394432 8246642628216 1024 true (entry 0x8004008012345678) := by rfl
#print axioms hopper
theorem last_address : encodes 2 18446742974197923840 18446744073709551612 4 true (entry 0x800004fffffffffc) := by rfl
#print axioms last_address

end Nvdriver.Channel
