extern "C" int printf(const char *, ...);
#define EI(c) __attribute__((enable_if(c, "")))
struct S { int v; int w; };
int g1(S s) EI(s.v == 1) { return 21; }
int g1(S s) { return 20; }
int g2(const S &s) EI(s.w == 2) { return 31; }
int g2(const S &s) { return 30; }
int gv;
int &rr(int x) EI(x > 1) { gv = 1; return gv; }
int &rr(int x) { gv = 2; return gv; }
int main() { printf("%d %d\n", rr(2), rr(0)); constexpr S c = {1, 2}; S n = {1, 2}; printf("%d %d %d %d %d\n", g1({1}), g1({2}), g1(c), g1(n), g1(S{1, 5})); printf("%d %d %d\n", g2(c), g2(n), g2({3, 2})); }
