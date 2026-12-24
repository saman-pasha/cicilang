struct G { int v; G(int x) : v(x) {} };
struct D : G { using G::G; };
struct A { G g; };
namespace n { int bs(const G &) { return 1; } int bs(const D &) { return 2; } }
struct W { static int s(G) { return 1; } static int s(D) { return 2; } int operator[](const G &) { return 1; } int operator[](const D &) { return 2; } int operator()(const G &) const { return 1; } int operator()(const D &) const { return 2; } W() {} W(G) {} W(D) {} };
int main() { W w; int r = n::bs(3); r += W::s(4); r += w[3]; r += w(3); W q(3); return r; }
