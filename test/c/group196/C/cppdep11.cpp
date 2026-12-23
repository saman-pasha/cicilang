struct [[deprecated("s")]] S { S() {} S(int); S(const S &) = default; int a; int f(); static int g(S x); };
S::S(int) : a(0) {}
int S::f() { return a; }
int S::g(S x) { return x.a; }
struct S;
struct Q { S s; friend struct S; S *p; Q(S x) : s(x) {} S get() { return s; } };
struct R : S { R() : S(1) {} using S::S; };
typedef int T [[deprecated]];
[[deprecated]] T dep1(T x);
[[deprecated]] T dep2(T x) { T y = x; return y; }
template <class X> struct V { X x; };
V<S> vs;
V<T> *vt;
int k1 = sizeof(S);
int k2 = sizeof(T) + (T)1 + T(2) + static_cast<T>(3);
S *mk() { return new S(1); }
S mk2() { return S(1); }
S mk3() { return S{2}; }
auto l = [](S s) -> S { S t = s; return t; };
int tf() { S::g(1); decltype(T(1)) w = 1; for (T i = 0; i < 2; i++) w++; if (T q = 1) w += q; try { throw T(1); } catch (T e) { w++; } return w; }
namespace [[deprecated("n")]] n { struct Z { int z; }; int h(); int y; }
n::Z z1; int k3 = n::h() + n::y; using namespace n; Z z2; namespace m = n; m::Z z3; using n::h;
enum [[deprecated("e")]] E { A, B [[deprecated("b")]], C }; enum class [[deprecated]] G { A1 }; enum H { D [[deprecated]] , F };
int k4 = A; int k5 = B; E e1 = C; G g1 = G::A1; int k6 = D + F; H h1 = H::D; E e2;
struct T2 { [[deprecated]] typedef int I; I i; struct [[deprecated]] J { int j; }; J j; }; T2::I ti; T2::J tj;
