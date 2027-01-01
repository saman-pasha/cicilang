#include <cstdio>
struct D { int v; ~D() { printf("-%d ", v); } };
struct N { D a; D b = D{7}; int k; };
D mk(int x) { return D{x}; }
D &rf(D &d) { return d; }
struct H { D d; D e = D{31}; D f{D{32}}; D g = mk(33); D h = {34}; H() : d(D{30}) {} H(int k) : d{D{k}}, e(mk(k + 1)), f(k > 3 ? D{k + 2} : mk(k + 3)) {} };
struct J { D d; J(D &x) : d(rf(x)) {} J(const D *p) : d(*p) {} };
struct K : H { D z; K() : H(5), z(D{50}) {} };
struct Nn { N n; Nn() : n(N{D{60}, D{61}, 3}) {} Nn(int) : n{D{62}} {} };
template <class T> struct Bx { T t; T u = T{70}; Bx(int k) : t(T{k}) {} };
int main() { { H h; printf("| "); } printf("\n"); { H h(1); printf("| "); } printf("\n"); { H h(4); printf("| "); } printf("\n"); { K k; printf("| "); } printf("\n");
  { D q{80}; J j(q); j.d.v++; printf("| "); } printf("\n"); { const D q{81}; J j(&q); j.d.v++; printf("| "); } printf("\n"); { Nn n; printf("| "); } printf("\n"); { Nn n(1); printf("| "); } printf("\n"); { Bx<D> b(71); printf("| "); } printf("\n");
  H *p = new H(9); printf("| "); delete p; printf("\n"); }
