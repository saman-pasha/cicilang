// a deprecated class by each road: its aliases in a file and a block, a base's name, a macro, a member beside a parameter of its name (1.6.196)
struct [[deprecated("o")]] Old { int v; static Old make(); int get(); Old *next; void set(Old *);};
Old Old::make() { Old o{1, nullptr}; return o; }
int Old::get() { return v; }
struct D1 : Old { Old *p; int k() { return p->v + Old::get(); } };
struct D2 : D1 { Old q; };
template <class T> T mk(T t) { return t; }
#define NEWOLD(x) Old x
struct M { [[deprecated("m")]] int m; int n; M() : m(1), n(m) {} [[deprecated]] void f(Old); void g(int m) { n = m; } };
enum class [[deprecated]] E : char { a, b };
typedef Old OA; typedef OA OB; using OC = OB *;
int h(M m) {
  using LO = Old; LO l1{}; typedef Old LT; LT l2{};
  NEWOLD(z){}; M *p = &m; int a = p->m + m.n;
  { typedef int Old; Old y = 1; a += y; }
  Old::make().get(); auto q = Old{2, 0}; auto e = E::a; switch (e) { case E::b: break; default: break; }
  auto f = [&](Old &x) { return x.v + m.m; };
  OB ob{}; OC oc = &ob; mk<Old>(q); mk(E(1));
  a += sizeof(Old) + alignof(Old) + sizeof(m.m);
  for (Old *it = &q; it; it = nullptr) a++;
  
  return a + f(q) + l1.v + l2.v + z.v + oc->v;
}
Old gg; const Old cg{}; 
extern "C" Old *cfn(const Old *);
int main() { return 0; }
