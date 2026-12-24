#define A [[nodiscard]]
#include <cstdio>
#include <type_traits>
#include <vector>
#include <string>
#include <functional>
struct S { int a; };
A int f(int x) { return x + 1; }
A S mk(int x) { return S{x}; }
A int *pf(int *p) { return p; }
A int &rf(int &p) { return p; }
struct B { A virtual int v() const { return 1; } A int m(int x) { return x; } A static int s(int x) { return x * 2; } virtual ~B() {} A virtual B *cl() { return this; } A explicit operator bool() const { return true; } A int operator+(int x) const { return x; } A int operator[](int i) const { return i; } A int operator()(int i) const { return i + 1; } };
struct D : B { int v() const override { return 2; } D *cl() override { return this; } };
struct E : B { A int v() const override { return 3; } };
template <class T> A T id(T x) { return x; }
template <class T> struct Box { T t; A T get() const { return t; } A const T &ref() const { return t; } };
template <class T> const char *nm(T) { return std::is_same<T, int>::value ? "int" : std::is_same<T, S>::value ? "S" : "?"; }
template <class R, class... X> const char *fn(R (*)(X...)) { return std::is_same<R, int>::value ? "int" : "?"; }
template <class R, class C, class... X> const char *mfn(R (C::*)(X...)) { return std::is_same<R, int>::value ? "int" : "?"; }
int ov(int) { return 1; } int ov(long) { return 2; } int ov(S) { return 3; }
A int fwd(int); int fwd(int x) { return x; }
int g1 = f(3);
int main() {
  auto x = f(1); auto s = mk(2); const auto &r = f(4); auto &&u = f(5); decltype(f(1)) y = 7; decltype(auto) z = f(8);
  printf("%d %d %d %d %d %d %s %s %s\n", x, s.a, r, u, y, z, nm(f(1)), nm(mk(1)), fn(f));
  static_assert(std::is_same<decltype(x), int>::value, ""); static_assert(std::is_same<decltype(f(1)), int>::value, ""); static_assert(std::is_same<decltype(rf(x)), int &>::value, "");
  std::vector<int> v{f(1), f(2)}; std::function<int(int)> h = f; auto l = [](int q) { return f(q); }; printf("%d %d %d %d\n", v[1], h(4), l(5), ov(f(1)) + ov(mk(1)));
  B b; D d; E e; B *pb = &d; printf("%d %d %d %d %d\n", b.v(), pb->v(), e.v(), b.m(3), B::s(4)); printf("%d %d %d %d\n", b ? 1 : 0, b + 3, b[4], b(5)); printf("%d %d\n", pb->cl() == pb, d.cl() == &d);
  Box<int> bx{9}; Box<std::string> bs{"hey"}; auto g = bx.get(); printf("%d %s %s %d %s\n", g, bs.get().c_str(), bs.ref().c_str(), id(6), nm(id(7)));
  int (*fp)(int) = f; int (B::*mp)(int) = &B::m; auto mq = &B::m; auto fq = &f; printf("%d %d %d %d %s\n", fp(1), (b.*mp)(2), (b.*mq)(3), fq(4), mfn(&B::m)); int k = 5; *pf(&k) = 6; rf(k) += 1; printf("%d %d %d %d\n", k, fwd(3), g1, true ? f(1) : 2);
  switch (f(1)) { case 2: printf("two\n"); } for (int i = 0; i < f(1); i++) printf("%d", i); printf("\n"); const int cc = f(2); int arr[] = {f(1), cc}; printf("%zu\n", sizeof(arr));
}
