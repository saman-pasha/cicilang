// an inline namespace's functions, classes, templates, object and enumeration, and sizeof's type by an alias in a namespace (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
namespace lb { inline namespace v1 {
int f(int);
int g(int x) { return x + 1; }
struct S { int m(); int k() { return 2; } static int s(int); };
template<class T> struct H { T get(T); };
template<class T> T tf(T v) { return v; }
int obj = 3;
enum E { E0 };
int h(E, S *, H<int> &);
}
int outer(int);
namespace deep { inline namespace d2 { int q(int); } int r(int); }
}
inline namespace top { int tfn(int); }
int main() { lb::S s; lb::H<int> hh; return lb::f(1) + lb::g(2) + s.m() + s.k() + lb::S::s(1) + hh.get(1) + lb::tf(2) + lb::tf(2.5) + lb::obj + lb::h(lb::E0, &s, hh) + lb::outer(1) + lb::deep::q(1) + lb::deep::r(2) + tfn(3) + lb::v1::f(5); }
namespace sz { using size_t = decltype(sizeof(int)); using st2 = decltype(sizeof(int)); size_t f(size_t, st2); template<class T> int which(T); int g() { return (int)f(3, 4) + which(sizeof(int)) + which(alignof(double)); } }
