// a memory function over a class that its bytes do not hold whole, and what the compiler zeroes itself (1.6.196)
#include <cstring>
#include <memory>
#include <string>
struct W { W() {} int a; };
struct I { int a = 1; };
struct Dc { Dc(const Dc &) = delete; Dc() = default; int a; };
struct Mo { Mo(Mo &&) {} Mo() {} int a; };
struct As { As &operator=(const As &) { return *this; } int a; };
struct Vb : virtual I { int c; };
struct St { std::string s; };
struct Up { std::unique_ptr<int> p; int k; };
struct Pr { private: int a; public: int b; };
struct Rf { int &r; };
struct Vol { volatile int a; };
struct Cn { const int a; };
struct Bs : W { int d; };
struct Bn : Mo { int d; };
struct Dv { virtual void f(); int a; };
struct Dd : Dv { int e; };
struct Arr { Dv d[2]; };
struct Vd { virtual ~Vd(); };
enum E { e1 };
namespace ns { struct Q { ~Q(); int a; }; struct Y { virtual void g(); }; }
template <class T> struct Tp { Tp(const Tp &) {} Tp() {} T t; };
typedef Mo Moo;
union Un { int a; float b; };
class Fwd;
void f(W *w, I *i, Dc *dc, Mo *mo, As *as, Vb *vb, St *st, Up *up, Pr *pr, Rf *rf, Vol *vo, Cn *cn, Bs *bs, Bn *bn, Dd *dd, Arr *ar, E *e, ns::Q *q, ns::Y *y, Tp<int> *tp, Moo *m2, Un *un, Fwd *fw, void *v, char *c) {
  memset(w, 0, 4); memset(i, 0, 4); memset(dc, 0, 4);
  memset(mo, 0, 4);
  memset(as, 0, 4);
  memset(vb, 0, 4);
  memset(st, 0, 4);
  memset(up, 0, 4);
  memset(pr, 0, 4); memset(rf, 0, 4); memset(vo, 0, 4); memset(cn, 0, 4); memset(bs, 0, 4);
  memset(bn, 0, 4);
  memset(dd, 0, 4);
  memset(ar, 0, 4); memset(e, 0, 4);
  memset(q, 0, 4);
  memset(y, 0, 4);
  memset(tp, 0, 4);
  memset(m2, 0, 4); memset(un, 0, 4); memset(fw, 0, 4);
  memcpy(v, mo, 4); memcpy(mo, v, 4); memcpy(c, dd, 4); memmove(c, dd, 4); memcmp(c, dd, 4); memcmp(mo, mo, 4);
  Mo ma[2]; memset(ma, 0, 4); memset(ma + 1, 0, 4); memset(&ma, 0, 4); Dv da[2]; memset(da, 0, 4);
  bzero(mo, 4); memset(mo, 0, sizeof(mo)); memset(
    mo, 0, 4); std::memset(mo, 0, 4); __builtin_memset(mo, 0, 4); memset((void *)mo, 0, 4); memset((char *)mo, 0, 4);
  memset(dd, 0, sizeof(dd)); memcpy(dd, dd, sizeof(*dd)); if (0) memset(mo, 0, 4);
}
struct Vk { Dv d; int k; };
void h3() {
  Dv da[2] = {};
  Arr b{};
  Dv *p = new Dv();
  Vk v = Vk();
  Vk w{};
  Dv *q = new Dv[3]();
  static Arr s = {};
  Vk x[2] = {{}, {}};
  delete p; delete[] q;
}
struct Kk { Vk v; Arr a; Kk() : v(), a() {} };
Kk k() { return Kk(); }
template <class T> T z() { return T(); }
Vk y = z<Vk>();
