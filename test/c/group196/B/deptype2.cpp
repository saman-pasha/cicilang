// uses of deprecated enumerations, enumerators, namespaces, typedefs and class templates (1.6.196)
enum E { e1 [[deprecated]], e2 [[deprecated("m2")]] = 5, e3 = e1 };
enum [[deprecated("f")]] F { f1, f2 = f1 };
enum class [[deprecated]] G { g1 };
enum class H { h1 [[deprecated("hh")]] };
namespace [[deprecated("ns")]] N { int x; struct In { int q; }; void fn(); }
namespace M { typedef int T [[deprecated]]; struct [[deprecated]] C { int c; }; T t0 = 1; }
using namespace M;
template <class T> struct [[deprecated("w")]] W { T t; };
template <class T, class U> struct [[deprecated]] W2 { T t; U u; };
[[deprecated]] typedef long TL;
void sw(E e) { switch (e) { case e1: break; case e2: break; default: break; } }
F ff = f1;
int main() {
  int a = e1 + e2;
  G g = G::g1;
  H h = H::h1;
  N::x = 3; N::In in; N::fn();
  using namespace N;
  M::T t = 1; T t2 = 2; C c; M::C c2;
  W<int> w; W<W<int>> ww; W2<int, char *> w2; W2<int,E> w3;
  TL tl = 3; const TL *ptl = &tl;
  return a + x;
}
namespace NA = N;
struct Der : C { C cc; Der(); };
Der::Der() { C k; }
template <class T> void tt(T t) { C ck; }
void ti() { tt(1); }
auto lam = [](C c) -> C { return c; };
C arr[3], *parr = arr;
void (*pf)(C) = nullptr;
int sz = sizeof(M::C) + sizeof(struct C);
