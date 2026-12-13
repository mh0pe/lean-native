"""Emit the indexed workload through LLVM's independent NVPTX backend."""
from pathlib import Path
import sys
import llvmlite.binding as llvm

ir = """
target triple = "nvptx64-nvidia-cuda"
declare i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.ntid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.tid.x()
define ptx_kernel void @native_hello(ptr addrspace(1) %output, i32 %seed, i32 %n) {
  %b = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
  %w = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x()
  %t = call i32 @llvm.nvvm.read.ptx.sreg.tid.x()
  %base = mul i32 %b, %w
  %i = add i32 %base, %t
  %valid = icmp ult i32 %i, %n
  br i1 %valid, label %write, label %done
write:
  %id = zext i32 %i to i64
  %p = getelementptr i32, ptr addrspace(1) %output, i64 %id
  %product = mul i32 %i, 2654435769
  %value = xor i32 %product, %seed
  store i32 %value, ptr addrspace(1) %p, align 4
  br label %done
done:
  ret void
}
"""
llvm.initialize_all_targets()
llvm.initialize_all_asmprinters()
module = llvm.parse_assembly(ir)
module.verify()
machine = llvm.Target.from_triple(module.triple).create_target_machine(cpu="sm_70", features="+ptx80", opt=3)
Path(sys.argv[1]).write_text(machine.emit_assembly(module))
print("LLVM", llvm.llvm_version_info)
