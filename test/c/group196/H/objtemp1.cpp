// a class that a call returns in memory, used where it stands: the object that the call made, whose address it may hold
#include <cstdio>
#include <cstdint>
#include <cstddef>
struct S { uintptr_t self; int v; S(int a) : self((uintptr_t)this), v(a) {} S(const S &o) : self((uintptr_t)this), v(o.v) {} S(S &&o) : self((uintptr_t)this), v(o.v) {} S &operator=(const S &o) { v = o.v; return *this; } int ok() const { return self == (uintptr_t)this ? v : -1; } };
struct J { S s; int ok() const { return s.ok(); } };
struct D { S s; D(int a) : s(a) {} ~D() { std::printf("~%d ", s.v); } int ok() const { return s.ok(); } };
struct P { int n; J val() { return {S(n)}; } J val2() { S t(n); return {t}; } J val3() { S t(n); return {static_cast<S &&>(t)}; } J val4() { J j{S(n)}; return j; } S one() { return S(n); } D two() { return D(n); } };
struct V { virtual S get(int a) const { return S(a); } virtual ~V() {} }; struct W : V { S get(int a) const override { return S(a + 10); } };
struct Q { J j; Q(int n) : j{S(n)} {} J take() { return static_cast<J &&>(j); } J copy() const { return j; } };
static S one(int a) { return S(a); } static D two(int a) { return D(a); } static J mk(int n) { return {S(n)}; } static J pass(J j) { return j; }
static int see(const S &s) { return s.ok(); } static int seed(const D &s) { return s.ok(); } static int seej(const J &j) { return j.ok(); }
int main() {
  std::printf("%d %d %d %d ", P{1}.val().ok(), P{2}.val2().ok(), P{3}.val3().ok(), P{4}.val4().ok()); std::printf("%d %d %d\n", mk(5).ok(), P{6}.one().ok(), P{7}.two().ok());
  P p{8}; std::printf("%d %d ", p.val().ok(), p.val4().ok()); J a = p.val(); std::printf("%d %d %d ", seej(p.val()), seej(pass(a)), pass(p.val2()).ok()); Q q(9); std::printf("%d %d\n", q.copy().ok(), q.take().ok());
  const J &r = p.val3(); auto f = [&]() { return p.val2(); }; std::printf("%d %d\n", r.ok(), f().ok());
  for (int c = 0; c < 2; c++) {
    std::printf("%d ", (c ? one(1) : one(2)).ok()); std::printf("%d ", see(c ? one(3) : one(4))); std::printf("%d ", (c ? two(5) : two(6)).ok()); std::printf("%d ", seed(c ? two(7) : two(8)));
    const S &t = c ? one(9) : one(10); std::printf("%d ", t.ok()); std::printf("%d ", (c ? S(11) : one(12)).ok()); S l(13); std::printf("%d ", (c ? l : one(14)).ok()); std::printf("%d\n", (one(1), one(15)).ok());
  }
  W w; const V &v = w; std::printf("%d ", v.get(1).ok()); S (*g)(int) = one; std::printf("%d %d ", g(2).ok(), see(g(3))); S (V::*m)(int) const = &V::get; std::printf("%d\n", (v.*m)(4).ok()); return 0;
}
