#define OLD __attribute__((deprecated("mac")))
struct OLD S { int a; };
struct Plain { int S; int q; };
class [[deprecated]] C2 { public: C2(int x) : v(x) {} int get() const { return v; } C2 &self() { C2 t(1); return *this; } private: int v; };
template <class T> struct [[deprecated("tm")]] TT { T t; };
template <class T> struct Holder { T h; };
TT<int> t1; Holder<C2> *h1; Holder<TT<int>> h2;
namespace a { struct [[deprecated("in a")]] In { int i; }; In x1; namespace b { In x2; } }
a::In x3; namespace a { In x4; } struct In { int o; }; In x5;
typedef void (*FP)(int) __attribute__((deprecated)); FP fp1;
using Fn [[deprecated("fn")]] = int (*)(int); Fn fn1; Fn fn2 = nullptr, fn3;
int g(const C2 &c, C2 *p) { C2 loc = c; auto z = reinterpret_cast<C2 *>(p); return loc.get() + z->get() + (int)sizeof(C2) + alignof(C2); }
struct Der : public C2, private a::In { using C2::C2; Der(); C2 mk(); C2 *m; }; Der::Der() : C2(2) {} C2 Der::mk() { return C2(3); }
extern "C" { struct [[deprecated]] XC { int x; }; XC xc; }
[[deprecated]] C2 *old1(C2 *); struct [[deprecated]] Fw; Fw *fw; void h(Fw *, Fw &);
enum class [[deprecated("ec")]] Ec : int { P, Q }; Ec ec = Ec::P; int sw(Ec e) { switch (e) { case Ec::P: return 1; case Ec::Q: return 2; } return 0; }
