// ... a function's or an object's name hides the class's, `h(5)' a call (1.6.218; [basic.scope.hiding]/2)
#include <cstdio>
struct h { int a; }; int h(int a) { return a + 1; }
struct k { int a; }; auto k = [](int a) { return a + 2; };
struct m { int a; };
namespace n { struct p { int a; }; int p(int a) { return a + 4; } int q() { return p(1); } }
int main() {
  auto m = [](int a) { return a + 3; };
  std::printf("%d %d %d %d\n", h(1), k(1), m(1), n::q());
  return 0;
}
