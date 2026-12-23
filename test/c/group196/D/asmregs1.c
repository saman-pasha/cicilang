/* a name that is no register: a block's register variable's and a clobber's; and the names that stand (1.6.196) */
int f(int a) {
  register int r __asm__("nosuch") = 1;
  register int q __asm__("rax") = 1;
  register long w __asm__("eax") = 1;
  register int e __asm__("r12") = a, g __asm__("xx") = 2, h = 3;
  int o; __asm__("mov %1, %0" : "=r"(o) : "r"(e) : "bogus");
  __asm__("nop" : : : "memory", "cc", "rax", "eax", "ax", "al", "r8", "r9d", "r15b", "xmm3", "%rcx", "st", "st(1)", "mm2", "ymm15", "zmm31", "k1", "flags", "dirflag", "fpsr", "esi", "di", "dh");
  __asm__("nop" : : : "k8", "xmm32", "r32"); __asm__("nop" : : : "st(8)", "rxx");
  return r + q + e + g + h + o + (int)w;
}
int main(void) { return 0; }
