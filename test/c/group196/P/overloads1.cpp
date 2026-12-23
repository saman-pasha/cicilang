// a name of many overloads (1.6.196): each call its own, those that none fits in clang++'s words with K
extern "C" int printf(const char *, ...);
#define D1(n) struct S##n { int v; }; static int f(S##n s) { return s.v + n; } static int g(const S##n &s, int k) { return s.v * k + n; }
D1(0) D1(1) D1(2) D1(3) D1(4) D1(5) D1(6) D1(7) D1(8) D1(9) D1(10) D1(11) D1(12) D1(13) D1(14) D1(15)
static int f(int a) { return -a; }
static int f(const char *s) { return s[0]; }
struct No { int q; };
#define C1(n) { S##n s{n}; r = r * 7 + f(s) + g(s, 3); }
int main() {
  unsigned r = 0; No no{1}; (void)no;
  C1(0) C1(1) C1(2) C1(3) C1(4) C1(5) C1(6) C1(7) C1(8) C1(9) C1(10) C1(11) C1(12) C1(13) C1(14) C1(15)
  r += f(5) + f("x");
#if K == 1
  r += f(no);
#elif K == 2
  r += g(no, 1);
#elif K == 3
  r += f(1, 2);
#endif
  printf("%u\n", r);
  return 0;
}
