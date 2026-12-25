extern "C" int printf(const char *, ...);
#include <new>
#include <vector>
#include <string>
struct B { virtual ~B() { printf("~B\n"); } int b = 1; };
struct D : B { ~D() { printf("~D\n"); } int d = 2; };
struct P { ~P() { printf("~P\n"); } };
struct Q : P { ~Q() { printf("~Q\n"); } };
namespace n { struct R { ~R() { printf("~R\n"); } }; template <class T> struct V { T t; ~V() { printf("~V\n"); } }; }
template <class T> void kill(T *p) { p->~T(); }
template <class T> void kill2(T &p) { p.~T(); }
template <class T> void kill3(T *p) { p->T::~T(); }
alignas(16) char buf[256];
int main() {
  B *b = new (buf) D; b->~B();
  D *d = new (buf) D; d->~D();
  b = new (buf) D; b->B::~B();
  d = new (buf) D; d->D::~D();
  d = new (buf) D; d->B::~B();
  B &r = *new (buf) D; r.~B();
  Q *q = new (buf) Q; q->~Q(); q = new (buf) Q; q->P::~P();
  n::R *x = new (buf) n::R; x->~R(); x = new (buf) n::R; x->n::R::~R(); x = new (buf) n::R; x->R::~R();
  n::V<int> *v = new (buf) n::V<int>; v->~V(); v = new (buf) n::V<int>; v->~V<int>(); v = new (buf) n::V<int>; v->n::V<int>::~V();
  std::string *s = new (buf) std::string("a long string that has its memory on the heap"); s->~basic_string();
  s = new (buf) std::string("a long string that has its memory on the heap"); using std::string; s->~string();
  std::vector<int> *w = new (buf) std::vector<int>(5); w->~vector(); w = new (buf) std::vector<int>(5); w->std::vector<int>::~vector();
  int i = 3; typedef int I; i.~I(); int *ip = &i; ip->~I(); ip->I::~I();
  b = new (buf) D; kill(b); q = new (buf) Q; kill(q); kill(ip); b = new (buf) D; kill2(*b); q = new (buf) Q; kill3(q);
  D ld; { B *lb = new D; delete lb; }
  printf("%d\n", i);
}
