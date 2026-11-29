// The type names that the rule of a type name that nothing declares keeps behind a pointer, a reference, a signature,
// a member, a typedef, a cast, a new-expression, a template's argument and a lambda's parameter (1.6.63)
#include <cstdio>
#include <string>
#include <vector>
#include <memory>
namespace geo { struct Pt { int x, y; }; using Num = long; struct Box { Pt *corner; Num area; }; }
namespace far { namespace deep { struct Leaf { int v; }; } }
using namespace geo;
struct Fwd;                                            // declared, never defined: a pointer to it is a type
class Opaque;
struct Holder {
  using Count = int;
  struct Inner { int k; };
  enum Kind { A, B };
  Count *pc;                                           // the class's own alias, behind a pointer
  Inner *pi;                                           // the class's own nested class
  Kind *pk;
  Fwd *pf;
  Opaque *po;
  int get(Count *c, Inner *i) const { return *c + i->k; }
};
struct Derived : Holder { Count *more; Inner *other; };
typedef Pt *PtPtr;                                     // a namespace's type through `using namespace', in a typedef
using PtRef = Pt &;
template <class T> struct Wrap { T *p; T *get() { return p; } };
template <class T> int deref(T *p) { return *p; }
int sum(const Pt *p, Num *n) { return p->x + p->y + (int)*n; }
Pt *make(int x) { return new Pt{x, x + 1}; }
far::deep::Leaf *leaf(far::deep::Leaf *l) { return l; }
enum Color { Red, Green };
template <int K> struct AK { int v = K; };            // a template's arguments that name a constant and an enumerator
constexpr int K2 = 3;
int main() {
  Pt pt{3, 4};
  Num n = 5;
  Pt *pp = &pt;
  PtPtr q = pp;
  PtRef r = pt;
  Num *pn = &n;
  Holder::Count c = 6;
  Holder::Inner in{7};
  Holder h{&c, &in, nullptr, nullptr, nullptr};
  Fwd *f = nullptr;
  Opaque *o = static_cast<Opaque *>(nullptr);
  void *v = (Pt *) &pt;
  Wrap<Pt> w{pp};
  Wrap<Holder::Inner> wi{&in};
  std::string s = "abc";
  std::string *ps = &s;
  std::vector<Pt *> vp{pp, q};
  std::unique_ptr<Pt> up(make(8));
  far::deep::Leaf lf{9};
  Color col = Green;
  Color *pcol = &col;
  auto add = [](Pt *a, Num *b) { return a->x + (int)*b; };
  Derived d{};
  int *pi = new int(10);
  AK<K2> ak2;
  AK<Green> akg;
  Pt *np = new Pt{11, 12};
  std::printf("%d %d %d %d %d\n", sum(pp, pn), q->y, r.x, (int)*pn, h.get(&c, &in));
  std::printf("%d %d %d %d %zu\n", f == nullptr, o == nullptr, v != nullptr, w.get()->x + wi.get()->k, ps->size());
  std::printf("%zu %d %d %d %d\n", vp.size(), up->x + up->y, leaf(&lf)->v, (int)*pcol, add(pp, pn));
  std::printf("%d %d %d %d %d %d\n", d.more == nullptr, deref(pi), np->x + np->y, deref(&c), ak2.v, akg.v);
  delete pi; delete np;
  return 0;
}
