#include <map>
#include <string>
#include <tuple>
struct A2 { int x, y; }; struct D { int x; ~D() {} }; struct S { std::string s; int n; };
int f(std::map<int, int> &m, std::pair<int, int> &p, int (&ar)[2]) {
  auto [q1, q2] = A2{};
  auto &[r1, r2] = p;
  auto [s1, s2] = p;
  auto [t1, t2] = ar;
  auto [d1] = D{1};
  auto [u1, u2] = A2{}; u1 = 2;
  auto [v1, v2] = S{};
  const auto &[w1, w2] = S{};
  auto [z1, z2, z3] = std::tuple<int, char, long>(1, 'c', 2);
  for (auto [k, v] : m) { }
  for (auto &[k2, v2] : m) { k2; }
  [[maybe_unused]] auto [n1, n2] = p;
  auto [n3, n4]{p};
  return 0; }
template <class T> int g(T a) { auto [i1, i2] = A2{}; int k = 3; return 0; }
int main() { return g(A2{}); }
