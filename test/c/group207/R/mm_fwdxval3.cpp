extern "C" int printf(const char *, ...);
#include <utility>
struct S { int v; S(int x) : v(x) {} }; S gs(7); struct R { S &r; S a; const S c; const S ar[2]; const int k; S &&w; }; R mk(int x) { return R{gs, S(1), S(2), {S(3), S(x)}, 4, static_cast<S &&>(gs)}; }
template <class U> int kd(U &&) { return 1; } template <class U> int kd(U &) { return 2; } template <class U> int kd(const U &&) { return 3; } template <class U> int kd(const U &) { return 4; }
int main() { R l = mk(1); const R c = mk(2); int n = 0; printf("%d%d%d%d%d", kd(mk(1).c), kd(mk(1).ar[1]), kd(mk(1).k), kd(mk(1).r), kd(mk(1).w)); printf(" %d%d%d%d%d%d", kd(static_cast<R &&>(l).r), kd(static_cast<R &&>(l).w), kd(static_cast<R &&>(l).c), kd(std::move(l).r), kd(std::move(l).w), kd(std::move(l).ar[0]));
  printf(" %d%d%d%d%d", kd(static_cast<const R &&>(c).a), kd(static_cast<const R &&>(c).r), kd(std::move(c).a), kd(std::move(c).r), kd((&l)->r)); printf(" %d%d%d%d\n", kd((n++, mk(1).c)), kd((n++, mk(1).a)), kd(l.r), kd((n++, l.w))); }
