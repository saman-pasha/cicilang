extern "C" int printf(const char *, ...);
int tw(int x) { return 2 * x; }
struct Sur { using FP = int (*)(int); FP f; Sur() : f(tw) {} operator FP() const { return f; } };
struct H { Sur s; int m() { return s(4) + this->s(5); } int c() const { return s(6); } };
struct Fn { int operator()(int k) { return k; } int operator()(int k) const { return -k; } };
struct HF { Fn f; int m() { return f(1); } int c() const { return f(1); } int d() const { return this->f(2); } };
Sur gs; Sur mk() { return Sur(); }
int main() { H h; const H ch; H *p = &h; HF hf; const HF chf; const HF *cp = &hf;
  printf("%d %d %d %d\n", h.m(), h.c(), h.s(7), p->s(8)); printf("%d %d %d\n", gs(9), mk()(10), ch.s(11));
  printf("%d %d %d %d %d %d\n", hf.m(), hf.c(), hf.d(), hf.f(3), chf.f(3), cp->f(4)); }
