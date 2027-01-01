/* A SYSTEM HEADER'S FUNCTIONS AND CLASS OF C++ LINKAGE BY THEIR ITANIUM NAMES (1.6.196): each called by its symbol too, as a library
   that clang++ built would define it; a header's function of C linkage keeps C's */
#include <lk_cxnames.h>
#include <cstdio>
extern int p_up(int) __asm__("_Z5lk_upi");
extern int p_ov1(int) __asm__("_Z5lk_ovi");
extern int p_ov2(double, const char *) __asm__("_Z5lk_ovdPKc");
extern int p_im(const LkC *, int) __asm__("_ZNK3LkC2imEi");
extern int p_st(int) __asm__("_ZN3LkC2stEi");
extern void p_add(LkC *, int) __asm__("_ZN3LkCpLEi");
extern int p_va(int, ...) __asm__("_Z5lk_vaiz");
extern int p_cl(int) __asm__("lk_cl");
int main() {
  LkC c(4);
  c += 1;
  printf("%d %d %d %d %d %d\n", lk_up(1), lk_ov(2), lk_ov(1.5, "a"), c.im(3), LkC::st(2), lk_cl(9));
  p_add(&c, 10);
  printf("%d %d %d %d %d %d\n", p_up(1), p_ov1(2), p_ov2(1.5, "a"), p_im(&c, 3), p_st(2), p_cl(9));
  printf("%d %d\n", lk_va(1, 2), p_va(2, 3));
  return 0;
}
