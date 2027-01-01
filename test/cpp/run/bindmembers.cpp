// A STRUCTURED BINDING'S NAMES ARE THE HIDDEN OBJECT'S MEMBERS (1.6.186; [dcl.struct.bind]/1 and /5, [dcl.type.decltype]/1.1):
// each name refers to its member or element, by value as by reference -- their distance is the members' --, decltype of a name
// is its referenced type, a bit-field's name a copy, a volatile head's names volatile, in a range-based for too, and a reference
// to a const object's pointer member a reference to a const pointer
#include <cstdio>
#include <type_traits>
#include <utility>
#include <tuple>
struct P { int a; double b; };
struct B { int x : 3; int y : 5; };
struct PP { int *p; int n; };
struct S { int a; long c; int &r; };
int main() {
  P p{1, 2.5};
  auto [a, b] = p;
  auto &[ra, rb] = p;
  const auto [ka, kb] = p;
  const auto &[ca, cb] = p;
  std::printf("%d%d%d%d\n", (int)std::is_same_v<decltype(a), int>, (int)std::is_same_v<decltype(ra), int>, (int)std::is_same_v<decltype(ka), const int>, (int)std::is_same_v<decltype(ca), const int>);
  std::printf("%td %td\n", (char *)&b - (char *)&a, (char *)&rb - (char *)&ra);
  a = 5; ra = 7; std::printf("%d %d %d %g %g\n", a, p.a, ra, kb, cb);
  int arr[3] = {4, 5, 6};
  auto [x, y, z] = arr;
  auto &[rx, ry, rz] = arr;
  rx = 40; x = 9;
  std::printf("%td %td %d %d %d %d\n", (char *)&z - (char *)&x, (char *)&rz - (char *)&rx, arr[0], x, y + ry, (int)std::is_same_v<decltype(x), int>);
  B bf{1, 9};
  auto [bx, by] = bf;
  by = 3; std::printf("%d %d %d %d\n", bx, by, bf.y, (int)std::is_same_v<decltype(bx), int>);
  std::tuple<int, char, double> t{1, 'c', 2.0};
  auto [t0, t1, t2] = t;
  auto &[u0, u1, u2] = t;
  u0 = 3;
  std::printf("%d %c %g %d %c %g %d%d\n", t0, t1, t2, std::get<0>(t), u1, u2, (int)std::is_same_v<decltype(t1), char>, (int)std::is_same_v<decltype(u1), char>);
  std::pair<int &, double> pr{arr[1], 1.5};
  auto [pa, pb] = pr;
  pa = 77;
  std::printf("%d %g %d\n", arr[1], pb, (int)std::is_same_v<decltype(pa), int &>);
  int zz = 7;
  S s{1, 3, zz};
  auto [sa, sc, sr] = s;
  sr = 11;
  std::printf("%d %td %d %d\n", zz, (char *)&sc - (char *)&sa, (int)std::is_same_v<decltype(sr), int &>, (int)std::is_same_v<decltype(sa), int>);
  P ps[2] = {{1, 1.5}, {2, 2.5}};
  for (auto [m, n] : ps) std::printf("%td %g\n", (char *)&n - (char *)&m, n);
  for (auto &[m, n] : ps) m += 10;
  long tot = 0;
  for (volatile auto [m, n] : ps) tot += m;
  for (const volatile auto [m, n] : ps) tot += m;
  for (volatile auto &[m, n] : ps) { m = m + 1; tot += (long)n; }
  std::printf("%d %d %ld\n", ps[0].a, ps[1].a, tot);
  int v = 1;
  const PP cp{&v, 2};
  auto &q = cp.p; *q = 5;
  const auto [cpp_, cn] = PP{&v, 3}; *cpp_ += 1;
  std::printf("%d %d\n", v, cn);
  return 0;
}
