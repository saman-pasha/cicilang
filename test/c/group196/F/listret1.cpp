// a member function's trailing result takes the list that its body returns
extern "C" int printf(const char *, ...);
struct P { int a; int b; };
struct S {
  int k;
  auto f() const -> P { return {k, 2}; }
  template <class T> auto g(T t) const -> P { return {(int)t, k}; }
  static auto h() -> P { return {7, 8}; }
  auto i() -> int { return {5}; }
};
template <class U> struct Q { U v; auto f() const -> P { return {v, 4}; } template <class W> auto m(W w) const -> Q<W> { if (w > 2) return {w}; return {}; } };
int main() {
  S s{1};
  printf("%d %d %d %d %d %d %d\n", s.f().a, s.f().b, s.g(3.5).a, s.g(2).b, S::h().b, s.i(), Q<int>{9}.f().a);
  printf("%.1f %.1f\n", Q<int>{9}.m(2.5).v, Q<int>{9}.m(1.5).v);
  return 0;
}
