// [[nodiscard]] on classes, enumerations and constructors (1.6.196)
#include <memory>
namespace N { struct [[nodiscard("w")]] E { int a; ~E(); E(int); E(); }; enum [[nodiscard]] F { f0 }; enum class [[nodiscard]] G { g0 }; struct [[nodiscard]] P { int q; }; }
struct Out { struct [[nodiscard]] In { int a; }; In mk(); static In st(); operator In(); };
template <class T> struct [[nodiscard]] Q { T t; };
template <class T> Q<T> mq(T);
template <class T> T id(T);
class __attribute__((warn_unused_result)) W { public: W(); int k; };
typedef N::P PP;
using R2 = Out::In;
struct Y { [[nodiscard("c")]] Y(int); [[nodiscard]] Y(); Y(int, int); };
struct Z : N::E {};
N::E e1(); N::F f1(); N::G g1(); N::P p1(); PP p2(); R2 r2(); W w1(); W *w2(); const N::P p3(); N::P &p4(); Z z1();
N::P operator+(N::P, N::P);
int main() {
  e1(); f1(); g1(); p1(); p2(); r2(); w1(); w2(); p3(); p4(); z1();
  Out o; o.mk(); Out::st();
  mq(3); id(N::P{1});
  N::E(3); N::E{4}; N::E(); N::P{5}; N::P(); PP{6}; W(); (N::E)3;
  Y(1); Y{2}; Y(); Y{}; Y(1, 2); (Y)5; static_cast<Y>(6);
  N::P a{1}, b{2}; a + b; a = b;
  if (1) e1(); else f1();
  for (p1(); 0; g1()) ;
  p1(), p2();
  (p1());
  (void)p1(); (void)Y(1);
  1 ? p1() : p2();
  [] { p1(); }();
  Q<int>{1};
  std::make_unique<int>(3);
  N::f0; (N::F)0; N::F(0);
  auto l = [] { return N::P{1}; }; l();
  p1().q;
  ({ p1(); });
  return 0;
}
