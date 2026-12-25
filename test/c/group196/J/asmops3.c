// ... and an input tied to an output of another type
struct R { int x; }; enum E { A };
void f(int p, char c, long l, float g, double d, struct R r, struct R r2, int *q, enum E e, _Bool b) {
  asm("nop %0" : "=r"(c) : "0"(l));
  asm("nop %1" : "=r"(c) : "0"(l));
  asm("nop %1" : "=r"(l) : "0"(c));
  asm("nop %0" : "=r"(l) : "0"(c));
  asm("nop %0" : "=r"(c) : "0"(77));
  asm("nop %0" : "=r"(c) : "0"(77L));
  asm("nop %0" : "=x"(g) : "0"(d));
  asm("nop" : "=x"(g) : "0"(d));
  asm("nop" : "=r"(r) : "0"(r2));
  asm("nop" : "=r"(r) : "0"(p));
  asm("nop" : "=r"(p) : "0"(r));
  asm("nop" : "=r"(e) : "0"(p));
  asm("nop" : "=r"(p) : "0"(b));
  asm("nop" : "=m"(p) : "0"(l));
  asm("nop" : "=m"(l) : "0"(p));
  asm("nop" : "=r"(d) : "0"(q));
  asm("nop" : [o] "=r"(d) : "[o]"(q));
}
