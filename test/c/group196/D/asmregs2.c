/* the names of aarch64's registers, and its global register variables (1.6.196) */
register double d8 __asm__("d8");
register int wsp __asm__("wsp");
register long fp __asm__("fp");
register long x29 __asm__("x29");
register long lr __asm__("lr");
register int spi __asm__("sp");
register long x0 __asm__("x0");
register int w0 __asm__("w0"); register int z0 __asm__("z0"); register float s1 __asm__("s1");
register struct S { int a; } sx0 __asm__("x0"); register struct S sp1 __asm__("sp");
void f(void) { __asm__("nop" ::: "x0", "w1", "v31", "z3", "p15", "sp", "fp", "lr", "s3", "d4", "r30", "za"); __asm__("nop" ::: "h0"); __asm__("nop" ::: "x32"); register long a __asm__("x9") = 1, b __asm__("rax") = 2; }
