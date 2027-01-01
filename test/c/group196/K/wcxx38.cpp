struct Base { virtual void f(int); int a; }; struct NV { virtual int h() = 0; }; struct NI : NV { int h(); }; struct FN final : NV { int h(); }; struct VD { virtual ~VD(); }; struct PL { int a; }; struct DD : Base { };
template <class T> void dt() { T *p = new T; delete p; }
void del() { Base *b = new Base; delete b; NV *n = new NI; delete n; FN *f = new FN; delete f; VD *v = new VD; delete v; PL *p = new PL; delete p; DD *d = new DD; delete d; dt<Base>(); }
class Fwd; struct Fwd { int z; };
struct A1; class A1; class A1 { }; struct A1 *a1; class A1 a2;
namespace n { class Q; struct Q { }; } struct Q; class Q; struct n::Q nq;
template <class T> struct TT; template <class T> class TT { };
struct Out { class In; struct In { }; class In *p; }; enum class EE { A }; class EE2 *e2; struct EE2 { };
void body() { struct Loc { }; class Fwd f; struct New *q; class New *r; (void)q; (void)r; (void)f; }
