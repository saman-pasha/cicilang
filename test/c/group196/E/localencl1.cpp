extern "C" int printf(const char *, ...);
struct In { int w = 100; };
struct Base { struct Bi { int b = 7; }; };
struct G : Base { struct In { int w = 1; }; typedef In Al; template <class U> struct Re { U u; Re(U x) : u(x) {} };
  int f() { struct L : In { int z = 2; } l; struct M : Re<int> { using Re<int>::Re; int q = 3; } m(5); struct N : Bi, private Al { int s() { return b + w; } } n; struct O : ::In {} o; return l.w * 1000 + l.z * 100 + m.u * 10 + m.q + n.s() + o.w; }
  static int g() { auto lam = [] { struct P : In { int e = 9; } p; return p.w + p.e; }; return lam(); } };
template <class T> struct H { struct In { T w; }; template <class U> struct Two { T t; U u; }; T v; T f() { struct L : In { T z; } l; l.w = v; l.z = 1; struct K : Two<char> { } k; k.t = v; k.u = 'a'; return l.w + l.z + k.t + (k.u == 'a') + sizeof(K); } };
int main() { G g; printf("%d %d\n", g.f(), G::g()); H<int> h{3}; H<short> s{4}; printf("%d %d\n", h.f(), s.f()); struct Q : In { } q; printf("%d\n", q.w); struct R : G::In { } r; printf("%d\n", r.w); }
