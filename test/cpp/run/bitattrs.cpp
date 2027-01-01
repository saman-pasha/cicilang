// GNU's attributes after a bit-field's width in C++ (1.6.169): the word `__attribute__' after the width's literal was the
// literal's suffix and the list its call, and a function that used the record was `not lowered yet'
extern "C" int printf(const char *, ...);
constexpr long operator""_k(unsigned long long v) { return (long)v * 1000; }   // a literal's suffix stays one
struct K { unsigned m : 5 __attribute__((unused)); unsigned n : 3 __attribute__((deprecated)); int o; };
struct P { char c; int w : 9 __attribute__((packed)); char d; } __attribute__((packed));
union U { short s : 4 __attribute__((unused)); char c; };
int main() {
  K k; k.m = 37; k.o = 1;
  P p; p.w = -3; p.c = 1; p.d = 2;
  U u; u.s = 9;
  printf("%d %d %d\n", (int)sizeof(K), (int)k.m, k.o);
  printf("%d %d %d\n", (int)sizeof(P), p.w, p.c + p.d);
  printf("%d %d\n", (int)sizeof(U), (int)u.s);
  long x = 7_k;
  printf("%ld\n", x);
  return 0;
}
