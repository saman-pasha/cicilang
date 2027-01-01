extern "C" int printf(const char *, ...);
namespace c0 {
struct S { int v; S(int a) : v(a) {} ~S() { v = 77; } }; S mk(int x) { return S(x); } struct P { int v; }; P pk(int x) { return P{x}; }
int run(int n) { S q(9); bool c = n > 5; const int &j = c ? mk(2).v : q.v; q.v = 5; P p{4}; const int &k = c ? pk(2).v : p.v; p.v = 6; int &&z = c ? 3 : static_cast<int &&>(p.v); p.v = 8; return j * 100 + k * 10 + z; }
}
namespace c1 {
struct S { int v; S(int a) : v(a) {} ~S() { v = 77; } }; S mk(int x) { return S(x); } struct P { int v; }; P pk(int x) { return P{x}; }
int run(int n) { S q(1); bool c = n > 5; const int &j = c ? mk(2).v : mk(1).v; q.v = 2; const S &k = c ? static_cast<S &&>(q) : q; q.v = 3; int m = 2; const int &w = c ? static_cast<int &&>(m) : m; m = 1; return j * 100 + k.v * 10 + w; }
}
namespace c2 {
struct P { int v, w; }; P pk(int x) { return P{x, x}; } struct N { int a[2]; char *s; double d; const char *cs; }; N nk() { return N{{1, 2}, 0, 2.5, "a"}; } enum class E { a, b }; struct EE { E e; bool b; }; EE ek() { return {E::b, true}; }
int run(int n) { bool c = n > 5; P p{4, 5}; const P &k = c ? static_cast<P &&>(p) : p; P &&m = !c ? static_cast<P &&>(p) : p; p.v = 6; const int &g = (c ? static_cast<P &&>(p) : p).w; p.w = 9; N x{{3, 4}, 0, 1.5, "b"}; const double &d = c ? nk().d : x.d; x.d = 9; const char *const &s = c ? nk().cs : x.cs; x.cs = 0; EE e{E::a, false}; const E &ee = c ? ek().e : e.e; e.e = E::b; const bool &b = c ? ek().b : e.b; e.b = true;
 int i = 1, &&r = c ? static_cast<int &&>(i) : i; r = 7; const int &z = c ? nk().a[1] : x.a[1]; x.a[1] = 50; (c ? i : i) = 3; return k.v + m.v * 2 + g * 3 + (int)d + (s[0] == 'b') * 20 + (ee == E::a) * 30 + !b * 40 + i + z; }
}
namespace c3 {
template <class A, class B> struct same { static const int v = 0; }; template <class A> struct same<A, A> { static const int v = 1; }; struct P { int v; }; P pk();
int run(int n) { bool c = n; int i = 1; P p{1}; return same<decltype(c ? static_cast<int &&>(i) : i), int>::v + same<decltype(c ? pk().v : i), int>::v * 2 + same<decltype((c ? pk().v : static_cast<int &&>(i))), int &&>::v * 4 + same<decltype(c ? static_cast<P &&>(p) : p), P>::v * 8 + same<decltype((c ? i : i)), int &>::v * 16; }
}
int main(int argc, char **) {
  printf(" = %d\n", c0::run(argc));
  printf(" = %d\n", c1::run(argc));
  printf(" = %d\n", c2::run(argc));
  printf(" = %d\n", c3::run(argc));
}
