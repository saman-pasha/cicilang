// 1.6.214: a member class of an instance is made where a use asks its definition ([temp.inst]/3): each that these arguments make none is only declared
struct H { typedef int type; static void g() {} }; struct NoInt { NoInt(const char *); };
template <class T> struct Q { struct I { static_assert(sizeof(T) == 1, "one"); T t; }; int k; I *p; I h(); void w(I); I &r(); static I s; int f() { I i{}; return i.t; } int g() { return 2; } };
Q<int> q; Q<char> pc; Q<char>::I ci; int a(Q<int>::I *p); int a(Q<int>::I);
template <class T> struct R { struct I { typedef typename T::type X; X x; }; union U { typename T::type t; int j; }; struct J { void f() { T::g(); } }; J j; typedef I J2; J2 *p2; U *u; struct D { I i; I *q; }; struct K : T { }; int k; int f() { I i; i.x = 1; return i.x; } };
R<int> r; R<H>::I ri; R<H>::U ru; R<H>::D rd;
template <class T> struct V { struct I { T t; I(int k) : t(k) {} }; struct A { T a[-1 + (int)sizeof(T) / 4]; }; int z = 4; }; V<NoInt> v; V<short> vs;
template <class T> struct Node { struct Data { T t; Node *n; Data() : t(), n(nullptr) {} }; Data d; struct Bad { typename T::nope z; }; Bad *b = nullptr; T get() { return d.t; } }; Node<int> n;
template <class T> auto ok(int) -> decltype(sizeof(typename R<T>::I)) { return 1; } template <class T> int sz() { return sizeof(typename R<T>::I); }
int main() { r.p2 = nullptr; r.u = nullptr; q.p = nullptr; r.k = 0; ri.x = 0; ru.t = 0; rd.i.x = 0; R<H> h; return q.g() - 2 + pc.f() + ci.t + r.k + ri.x + ru.t + rd.i.x + h.f() - 1 + v.z - 4 + vs.z - 4 + n.get() + (n.b != nullptr) + (r.u != nullptr) + ok<H>(0) - 1 + sz<H>() - 4; }
