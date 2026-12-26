extern "C" int printf(const char *, ...);
struct T { int v; T(int x) : v(x) { printf("+%d ", v); if (v == 9) throw 1; } T(const T &o) : v(o.v) {} ~T() { printf("~%d ", v); } }; struct P { T a, b; P(int x) : a(x), b(x) {} P(T p, T q) : a(p), b(q) {} }; struct S { P p; S(int x) : p(x) {} }; T mk(int x) { return T(x); }
void f(int x) { try { const T &c = P(T(x), T(5)).a; printf("c%d ", c.v); } catch (int) { printf("E "); } printf("\n"); } void g(int x) { try { const T &c = P(x).b; printf("c%d ", c.v); } catch (int) { printf("E "); } printf("\n"); } void h(int x) { try { const T &c = S(x).p.a; T &&d = P{T(1), T(x)}.b; const int &e = P(mk(2), mk(x)).b.v; printf("c%d ", c.v + d.v + e); } catch (int) { printf("E "); } printf("\n"); }
void i(bool b, int x) { try { const T &c = (b ? P(x) : P(T(1), T(x))).a; printf("c%d ", c.v); } catch (int) { printf("E "); } printf("\n"); }
int main() { f(1); f(9); g(1); g(9); h(1); h(9); i(true, 3); i(false, 3); i(true, 9); i(false, 9); return 0; }
