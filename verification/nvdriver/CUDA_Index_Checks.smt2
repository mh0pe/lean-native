; CUDA index and output checks for nvdriver and LeanNative
; Run with z3 CUDA_Index_Checks.smt2
; Expected results are unsat, unsat, unsat, sat, sat. The last two are controls.
; This is a hand-built bit-vector model. It does not invoke a compiler or GPU.
; No claim about memory validity, scheduling, runtime, or code generation follows.
;
; Reference sources
; https://github.com/nvdriver/nvdriver/blob/c1121e078279c175d18726fef2dbaa60e727ce1a/src/nvidia/src/compute/gv100.rs#L154-L156
; https://github.com/nvdriver/nvdriver/blob/c1121e078279c175d18726fef2dbaa60e727ce1a/tests/hardware/native_hello.cu
; https://github.com/Th0rgal/lean-native/blob/68c5de687655c3e12b4c8a2780316d77705b66c2/LeanNative/CUDA/MapLower.lean#L185-L197
; https://github.com/Th0rgal/lean-native/blob/68c5de687655c3e12b4c8a2780316d77705b66c2/LeanNative/CUDA/Eval.lean#L1100-L1146
; https://docs.nvidia.com/cuda/parallel-thread-execution/#integer-arithmetic-instructions-mad

(set-logic QF_BV)
(set-option :produce-models true)
(define-sort U32 () (_ BitVec 32))
(define-sort U64 () (_ BitVec 64))
(define-fun widen ((x U32)) U64 ((_ zero_extend 32) x))
(define-fun low ((x U64)) U32 ((_ extract 31 0) x))
(declare-const block U32)
(declare-const width U32)
(declare-const tid U32)
(declare-const seed U32)
(declare-const count U32)
(declare-const i U32)

; Original math after three zero extends, mul.lo.u64, and add.u64.
(define-fun current () U64
  (bvadd (bvmul (widen block) (widen width)) (widen tid)))
; Candidate after three mov.u32 reads into separate temporaries,
; cvt.u64.u32 of tid and mad.wide.u32 with the widened addend.
; Form the exact 32 x 32 product as the low 64 bits of a 128-bit product.
(define-fun wide-product ((x U32) (y U32)) U64
  ((_ extract 63 0) (bvmul ((_ zero_extend 96) x) ((_ zero_extend 96) y))))
(define-fun proposed () U64
  (bvadd (wide-product block width) (widen tid)))
(echo "1. Any global index mismatch for three arbitrary u32 inputs? Expect unsat.")
(push 1)
(assert (distinct current proposed))
(check-sat)
(pop 1)

; The Rust function is evaluated modulo 2^32. Compare against the low
; product and bitwise exclusive OR computed in an expanded register.
(define-fun rust-word ((s U32) (j U32)) U32
  (bvxor s (bvmul j #x9e3779b9)))
(define-fun ptx-word ((s U32) (j U32)) U32
  (low (bvxor (widen s) (bvmul (widen j) #x000000009e3779b9))))
(echo "2. Any word mismatch for an arbitrary seed and index? Expect unsat.")
(push 1)
(assert (distinct (rust-word seed i) (ptx-word seed i)))
(check-sat)
(pop 1)

; The CUDA source evaluates block * width + tid in unsigned 32-bit arithmetic.
; The proposed kernel keeps an unsigned 64-bit index through its guard.
; In the common domain, compare store eligibility, byte offset and value.
(define-fun cuda-id () U32 (bvadd (bvmul block width) tid))
(define-fun cuda-store () Bool (bvult cuda-id count))
(define-fun wide-store () Bool (bvult proposed (widen count)))
(define-fun offset ((j U64)) U64 (bvshl j #x0000000000000002))
(define-fun mismatch () Bool
  (or (distinct cuda-store wide-store)
      (and cuda-store
           (or (distinct (offset (widen cuda-id)) (offset proposed))
               (distinct (rust-word seed cuda-id) (ptx-word seed (low proposed)))))))
(echo "3. Any store difference if the global index fits in u32? Expect unsat.")
(push 1)
(assert (bvult current #x0000000100000000))
(assert mismatch)
(check-sat)
(pop 1)

(echo "4. The u32 source wraps at 2^32 and wrongly selects lane zero under a wide contract. Expect sat.")
(push 1)
(assert (= block #x00400000))
(assert (= width #x00000400))
(assert (= tid #x00000000))
(assert (= count #x00000001))
(assert mismatch)
(check-sat)
(get-value (cuda-id proposed cuda-store wide-store))
(pop 1)

(echo "5. With 2 blocks of 32 and count 63, a tid-only guard writes the last lane. Expect sat.")
(push 1)
(assert (= block #x00000001))
(assert (= width #x00000020))
(assert (= tid #x0000001f))
(assert (= count #x0000003f))
(assert (bvult tid count))
(assert (not wide-store))
(check-sat)
(get-value (tid proposed count wide-store))
(pop 1)
