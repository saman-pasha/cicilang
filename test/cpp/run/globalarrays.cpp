// a global array of objects is constructed element by element before main and destroyed after it, in the reverse (1.6.172): of
// its items -- a prvalue of the class, which is the element, a value, a braced list, a call --, of nothing past them, a static
// and a const one, a namespace's, the library's strings and vectors, a static data member's, one with no initializer and a
// constexpr class's
#include <cstdio>
#include <string>
#include <vector>
struct K { int v; K(int a) : v(a) {} K() : v(9) {} K(int a, int b) : v(a * b) {} ~K() { std::printf("~K %d\n", v); } };
int f() { return 6; }
K ka[] = {K(1), 2, {3, 4}, K{5}, f()};
static K ks[3] = {7};
const K kc[2] = {K(8), K(10)};
namespace n { K kn[2] = {11, 12}; std::string words[] = {"one", std::string("two"), {'x', 'y'}}; }
std::vector<int> vs[2] = {{1, 2, 3}, std::vector<int>(4, 7)};
struct W { static K sk[2]; };
K W::sk[2] = {20, 21};
struct C { int v; constexpr C(int a) : v(a) {} constexpr C() : v(9) {} };
C ca[2] = {C(1), C(2)};
C cb[3] = {4, 5};
constexpr C cc[2] = {C(6), C(7)};
C cz[2];
K kd[2];
int main() {
  std::printf("%d %d %d %d %d %d %d %d\n", ca[1].v, cb[1].v, cb[2].v, cc[1].v, cz[0].v, cz[1].v, kd[0].v, kd[1].v);
  std::printf("%d %d %d %d %d %d\n", ka[0].v, ka[1].v, ka[2].v, ka[3].v, ka[4].v, (int)(sizeof(ka) / sizeof(ka[0])));
  std::printf("%d %d %d %d %d %d %d\n", ks[0].v, ks[1].v, ks[2].v, kc[1].v, n::kn[1].v, W::sk[0].v, W::sk[1].v);
  std::printf("%s %s %s %d %d %d\n", n::words[0].c_str(), n::words[1].c_str(), n::words[2].c_str(), (int)vs[0].size(), (int)vs[1].size(), vs[1][3]);
  return 0;
}
