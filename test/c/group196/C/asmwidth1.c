// 1.6.214: an operand of another size than its x register on arm64
void f(int p, char c, long l, float g, double d, int *q, unsigned u, short s) {
  asm("add %0, %1, %2" : "=r"(p) : "r"(p), "r"(u));
  asm("add %w0, %w1, %w2" : "=r"(p) : "r"(p), "r"(u));
  asm("add %x0, %1" : "=r"(p) : "r"(l));
  asm("mov %0, %1" : "+r"(p), "=&r"(l) : : "cc");
  asm("mov %0, %1" : "=w"(g) : "w"(d));
  asm("ldr %w0, %1" : "=r"(p) : "m"(*q));
  asm("str %0, [%1]" :: "r"(s), "r"(q));
  asm("mov %[out], %[in]" : [out] "=r"(p) : [in] "ri"(c));
  asm("nop %0 %0" : "=r"(p));
  asm("nop\n"
      "mov %0, 1"
      : "=r"(p)
      : "rZ"(s));
  asm("mov %1, %0" :
      "=r"(l) :
      "r"(p));
  asm("nop" : "=r"(p));
  asm("%% %0" : "=z"(p));
  asm("%x0 %a1 %2" :: "r"(p), "r"(q), "S"(&f));
}
