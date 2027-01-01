extern "C" int printf(const char *, ...);
struct S { int v; }; struct D : S { int w; }; int ov(S &) { return 1; } int ov(const S &) { return 2; } int oi(int &) { return 1; } int oi(const int &) { return 2; } int ov(volatile S &) { return 3; } template <class U> int kd(U &) { return 1; } template <class U> int kd(const U &) { return 2; }
int main() { bool f = false; S s{1}; const S cs{2}; int i = 1; const int ci = 2; volatile S vs{3}; D d{}; const D cd{};
  printf("%d%d %d%d %d%d %d%d\n", ov(f ? s : cs), ov(f ? cs : s), oi(f ? i : ci), oi(f ? ci : i), kd(f ? s : cs), kd(f ? i : ci), ov(f ? s : (S &)d), ov(f ? s : (const S &)cd)); auto &r = f ? s : cs; auto &q = f ? i : ci; printf("%d%d %d %d%d\n", ov(r), oi(q), ov(f ? s : vs), kd(f ? d : cd), kd(f ? static_cast<const S &>(s) : s)); }
