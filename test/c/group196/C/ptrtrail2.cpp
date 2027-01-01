// 1.6.214: ... in a type's name, an array of pointers, a pointer to member and a result
extern "C" int printf(const char *, ...);
int f(int x) { return x; }
using F = auto(int) -> int; using P = auto (*)(int) -> long;
template <class T> struct R; template <class A, class B> struct R<A(B)> { static constexpr int k = sizeof(A); };
F f; F *q = f; auto h(int) -> int; auto h(int x) -> int { return x + 1; }
auto (&rf)(int) -> int = f; auto (*arr[2])(int) -> int = {f, h};
struct S { int v; auto get(int k) const -> int { return v * k; } };
auto (S::*pm)(int) const -> int = &S::get;
auto fpp(int k) -> auto (*)(int) -> int { return k ? f : h; }
int main() {
  P p = nullptr; S s{3};
  printf("%d %d %d %d %d %d %d\n", q(1), R<auto(char) -> long>::k, rf(2), arr[1](3), (s.*pm)(2), fpp(0)(1), p != nullptr);
}
