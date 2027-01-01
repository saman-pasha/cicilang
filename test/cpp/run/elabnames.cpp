// elaborated names that the program writes where a class's bare name stands (1.6.72)
#include <cstdio>
struct Fo { int v; };
class Ko { public: int v; };
class Fo fo3;                               // `class' over a struct
struct Ko ko;                               // `struct' over a class
class Ko ko2;                               // `class' over a class
namespace n { class Fo { public: int v = 7; }; template <class T> struct W { T t; }; }
class n::Fo nf;                             // a qualified name
struct n::W<int> nw;                        // a namespace's template-id
template <class T> struct B { T t; };
class B<int> bi;                            // a template-id
struct B<long> bl;
struct Out {
  class In { public: int w; };
  class In i;                               // a nested class, named in its class
  union U { int a; float b; };
  union U u;
  struct P { int q; };
  struct P p;
  int sum() { struct P l; l.q = 2; class In m; m.w = 3; return l.q + m.w + i.w + u.a + p.q; }
};
int get(class Fo *p) { return p->v; }      // a parameter
class Fo mk(int v) { class Fo f; f.v = v; return f; }   // a result and a local
int main() {
  fo3.v = 1; ko.v = 2; ko2.v = 3; nw.t = 4; bi.t = 5; bl.t = 6;
  Out o; o.i.w = 10; o.u.a = 20; o.p.q = 30;
  class Fo l = mk(8);
  std::printf("%d %d %d %d %d %d %d\n", fo3.v, ko.v, ko2.v, nf.v, nw.t, bi.t, (int)bl.t);
  std::printf("%d %d %d\n", o.sum(), get(&l), (int)(sizeof(class Fo) + sizeof(struct n::W<int>) + sizeof(class B<long>)));
  return 0;
}
