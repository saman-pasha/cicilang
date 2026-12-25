// COPIES OF A PLAIN STRUCT WITH A MEMBER OF RVALUE REFERENCE TYPE (1.6.219)
struct A3 { int x; int &&rr; };
struct B3 { B3(const B3 &) = delete; B3(); int k; }; struct C3 { B3 b; int z; };
int take(A3 a) { return a.x; }
int take2(int, C3 cc) { return 1; }
int take3(C3);
void tb(B3 bb);
struct M { void f(A3 q); static void g(C3 w); M(A3 e); M(); };
void t1(A3 &m, C3 &c, B3 &b) { take(m); take2(1, c); take3(c); tb(b); M z; z.f(m); M::g(c); M y(m); }
A3 g(A3 &m) { A3 o = m; return o; }
C3 g2(C3 &m) { C3 o = m; return o; }
B3 g3(B3 &m) { B3 o = m; B3 p = o; return o; }
C3 g4(C3 &m) { auto o = m; return m; }
int g5(C3 &m) { C3 o = m; int k = o.z; o.nosuch = 3; return o; }
int main() { return 0; }
