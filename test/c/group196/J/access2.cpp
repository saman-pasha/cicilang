// private constructors and destructors where they may be named: members, friends, nested classes, bases, the library's calls
#include <memory>
#include <vector>
#include <map>
#include <string>
template<class T> struct In;
class C { C() : a(1) {} int a; public: C(int x) : a(x) {} static C make() { return C(); } static C *mk() { C x; return new C; } friend int fr(); friend class Fr; template<class T> friend T tf(T); friend struct In<int>; int get() const { return a; } struct Ne { C *c; Ne() : c(nullptr) {} C mk() { C l; return l; } }; };
int fr() { C c; return c.a; }
class Fr { C m; public: Fr() {} int g() { C x; auto l = [] { C y; return y.a; }; return m.a + l(); } };
template<class T> T tf(T t) { C c; return t + c.a; }
template<class T> struct In { C c; In() {} int v() { return c.get(); } };
struct P { P(int v) : v(v) {} int v; protected: P(const P &) = default; P(double d) : v((int)d + 5) {} P() : v(9) {} };
struct Q : P { Q() : P(1.5) {} Q(int) {} Q(const Q &) = default; };
struct QQ : P { using P::P; QQ() {} };
class Si { Si() {} Si(const Si &) = delete; ~Si() {} public: static Si &get() { static Si s; return s; } int k = 3; };
class Bd { int x, y; Bd(int a, int b) : x(a), y(b) {} public: class B { int a = 0, b = 0; public: B &s(int i) { a = i; b = i + 1; return *this; } Bd build() { return Bd(a, b); } }; int sum() const { return x + y; } };
class Mk { struct Key {}; Mk() {} public: explicit Mk(Key) {} static std::shared_ptr<Mk> mk() { return std::make_shared<Mk>(Key{}); } int v = 7; };
class Un { Un(int i) : i(i) {} public: int i; static std::unique_ptr<Un> mk(int i) { return std::unique_ptr<Un>(new Un(i)); } };
class Pe { Pe() = default; public: Pe(int) {} static Pe a() { Pe p; return p; } int z = 1; };
int main() { Fr f; In<int> n; Q q, q1(1), q2(q); QQ qq; C::Ne ne; std::vector<C> v; v.push_back(C(3)); v.push_back(C::make()); std::map<int, std::string> m; m[1] = "a"; C *k = C::mk(); int r = k->get(); delete k; C cp = v[0]; C arr[2] = {1, 2}; C three = 3;
  int t = fr() + f.g() + tf(1) + n.v() + q.v + q1.v + q2.v + qq.v + Si::get().k + Bd::B().s(2).build().sum() + Mk::mk()->v + Un::mk(5)->i + Pe::a().z + cp.get() + arr[1].get() + three.get() + r;
  return t == 1 + 2 + 2 + 1 + 6 + 9 + 6 + 9 + 3 + 5 + 7 + 5 + 1 + 3 + 2 + 3 + 1 ? 0 : t; }
