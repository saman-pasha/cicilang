// what an asm statement may not say of its operands: the constraints, the places, the template
void f(int p, int *q) {
  asm("nop" : "r"(p));
  asm("nop" : "m"(p));
  asm("nop" : ""(p));
  asm("nop" : "=r"(3));
  asm("nop" : "=r"(p + 1));
  asm("nop" : "=m"(3));
  asm("nop" :: "=r"(p));
  asm("nop" :: "+r"(p));
  asm("nop" :: "zzq"(p));
  asm("nop" : "=zz"(p));
  asm("nop" : "=Q"(p));
  asm("nop" : "=r"(p) : "1"(p));
  asm("nop" :: "0"(p));
  asm("nop" : "=r"(*q) : "m"(3));
  asm("nop" : "=r"(f));
  asm("nop %2" : "=r"(p) : "r"(p));
  asm("nop %" : "=r"(p));
  asm("nop %[zz]" : [a] "=r"(p));
  asm("nop" : "=r"(p) : "[a]"(p));
  asm("nop" :: "m"(p + 1));
  asm("nop" : "=&r"(p), "=a"(p), "+m"(p), "=rm"(p), "=g"(p), "=X"(p) : "i"(3), "n"(p), "i"(p), "ri"(p));
}
