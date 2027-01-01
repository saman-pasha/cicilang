struct A { A() : k(3) {} int k; };
struct F; struct F { A a; }; struct F;
union U; union U { A a; int i; U() : i(2) {} ~U() {} }; union U;
class C; class C { public: A a; }; class C;
namespace n { struct G; struct G { A a; int q = 4; }; struct G; G mk(); }
n::G n::mk() { return G(); }
struct F *pf(struct F &f) { return &f; }
int main() { F f; U u; C c; n::G g = n::mk(); return f.a.k + pf(f)->a.k + u.i + c.a.k + g.q - 15; }
