// 1.6.214: a pack captured by reference, `[&as...]', in a function, over references, beside a value and in a member
#include <cstdio>
template <class... A> int sum(A... as) { return [&as...] { return (0 + ... + as); }(); }
template <class... A> void bump(A &...as) { auto l = [&as...](int k) { ((as += k), ...); }; l(2); l(3); }
template <class T, class... A> int both(T t, A... as) { return [t, &as...]() mutable { ((as += t), ...); return sizeof...(as); }() + (0 + ... + as); }
struct S { int d = 4; template <class... A> int m(A... as) { return [this, &as...] { return d * (1 * ... * as); }(); } };
int main() {
  int x = 1; long y = 10;
  bump(x, y); S s;
  std::printf("%d %d %ld %d %d %d\n", sum(1, 2, 3), x, y, both(5, 1, 2), s.m(2, 3), sum(7));
  return 0; }
