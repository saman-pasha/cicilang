/* a field that a member function assigns to itself (1.6.196) */
struct S { int m; int n; volatile int v; int a[2]; int b : 3;
  int f() { m = m; this->n = n; n = this->n; int k = 1; k = k; m = n; v = v; a[0] = a[0]; (m) = m; m = (n); b = b; if (k) m =
     m; return m = m; }
  S(int m) { m = m; } void g(S &o) { o.m = o.m; o.m = m; auto l = [this] { n = n; }; l(); m += m; } };
struct T : S { double q; T() : S(1) { q = q; m = m; } };
struct W { S *p; W &operator=(const W &); W() : p(nullptr) {} }; struct V { W w; void f() { w = w; } };
struct Q { int z; Q &operator=(const Q &o) = default; void c(Q o) { z = o.z; } };
int main() { S s(1); s.m = s.m; s.m = s.n; V().f(); Q a, b; a = b; a.c(b); return s.f(); }
struct SL { int n; void g() { auto l = [this] { n = n; this->n = n; }; l(); auto k = [&] { n = n; }; k(); } };
template <class X> struct U { X x; int y; void f(X p, int q) { y = y; x = x; p = p; q = q; this->y = y; } void h(int y) { { int x = 1; x = x; } y = y; } void g(X x) { x = x; this->x = this->x; } };
void useu(U<int> &a, U<char> &b) { a.f(1, 2); b.f(1, 2); a.g(1); }
