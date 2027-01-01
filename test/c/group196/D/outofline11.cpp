// what the rule of a definition out of its class keeps
struct D { static int q; static const int c = 3; int f(int) const; int f(); int f(int, int = 2); D(int); D(); ~D(); operator int(); int operator+(int) const; struct E { static int z; int g(); struct G { void h(); }; }; template <class T> int h(T); int va(int, ...); typedef int num; num n(num); D &operator=(const D &); static int arr[]; int (*pf(int))(int); union U { int i; int get(); }; enum class K { a }; K k(); void nx() noexcept; auto tr() -> int; inline int il(); virtual void v(); friend int fr(D); class Fwd; Fwd *fp; };
int D::q = 1; const int D::c; int D::arr[] = {1, 2}; int D::E::z = 2; void D::E::G::h() {} int D::U::get() { return i; } D::K D::k() { return K::a; } void D::nx() noexcept {} auto D::tr() -> int { return 1; } int D::il() { return 1; } void D::v() {} int fr(D) { return 1; }
class D::Fwd { public: int w; int m(); }; int D::Fwd::m() { return w; }
int D::f(int a) const { return a; } int D::f() { return 0; } int D::f(int a, int b) { return a + b; }
D::D(int a) { } D::D() { } D::~D() { } D::operator int() { return 1; } int D::operator+(int a) const { return a; } int D::E::g() { return 1; } int D::va(int a, ...) { return a; } D::num D::n(num x) { return x; } D &D::operator=(const D &) { return *this; }
template <class T> int D::h(T t) { return 1; } template <> int D::h(int t) { return 2; }
namespace n { struct K { int m(); }; int K::m() { return 1; } int nf(); extern int nv; namespace in { int d(); struct Q { Q(); }; } template <class T> T tf(T); inline namespace v1 { int iv(); } }
int n::nf() { return 1; } int n::nv = 1; int n::in::d() { return 1; } n::in::Q::Q() { }
template <class T> struct TC { T x; T get(); static int s; TC(T); struct In { int y(); }; }; template <class T> T TC<T>::get() { return x; } template <class T> int TC<T>::s = 1; template <class T> TC<T>::TC(T v) : x(v) { } template <class T> int TC<T>::In::y() { return 1; }
struct B1 { static int bq; void bf(); }; struct D1 : B1 { using B1::bf; static int ow; }; int B1::bq = 1; int D1::ow = 2; void B1::bf() {}
using DA = D; struct Late; struct Late { int l(); }; int Late::l() { return 1; }
#define MEM(C, n) int C::n
struct Mac { int a1(); static int a2; }; MEM(Mac, a1)() { return 1; } MEM(Mac, a2) = 2;
int main() { return 0; }
