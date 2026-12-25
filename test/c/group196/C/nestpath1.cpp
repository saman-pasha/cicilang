// A MEMBER OF A CLASS THAT A NESTED CLASS NESTS, complete there, by its path (1.6.214): `O::L x;' was `field has incomplete type 'O::L'', a valid program; a switch in
// a template's text whose condition depends, a template head's name beside a class's enumeration, and a nested class in a class template's default argument
extern "C" int printf(const char *, ...);
struct S { struct O { struct L { int m = 10; } l; }; O::L x; O::L y = {}; };
struct H { struct O { struct L { int m = 3; }; enum E { a, b = 4 }; }; struct T { O::L x; O::E e; }; class P { public: O::L y; } p; template <class T> struct Q { O::L z; T t; }; Q<int> q; };
enum class Op { a, b }; struct Code { Op op; int k; };
template <class T> int run(const T &s) { const auto &[op, k] = s; switch (op) { case Op::a: return 1; case Op::b: return k; } return 3; }
template <class T> int run2(const T &s) { switch (s.op) { case Op::a: return 1; case Op::b: return s.k; } return 3; }
template <class T> int wide(T s) { switch (s) { case 1L << 40: return 1; case 7: return 2; } return 3; }
struct Any { enum T { N, I } t; }; template <class T, T V> struct Seq { static T one() { return V; } };
template <class T> struct Df { struct N { int v = sizeof(T); }; static int f(int k = sizeof(N)) { return k; } static int g(int k = sizeof(N), int j = N{ 3 }.v) { return k + j; } enum E { e = 5 }; int h(E x = e, int y = E(1)) { return x + y; } };
int main() {
  S s; H::T t{}; H h; Code c = { Op::b, 5 }; printf("%d %d %d %d %d\n", s.x.m, s.y.m, t.x.m, h.p.y.m, h.q.z.m);
  printf("%d %d %d %d %d\n", run(c), run2(c), wide(1L << 40), wide(7), Seq<int, 9>::one()); printf("%d %d %d %d\n", Df<int>::f(), Df<int>::g(), Df<char>().h(), t.e);
  struct L { struct N { int v; N(int k = 6) : v(k) {} }; N y = N(8); int z = N().v; }; L l; printf("%d %d\n", l.y.v, l.z); return 0;
}
