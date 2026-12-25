// an array of instances as a member, of two dimensions too, which was copied as its bytes: a double free (1.6.214)
#include <cstdio>
#include <vector>
#include <vector.pl>
struct Pair { vector<int> vs[2]; int n; Pair() : n(0) {} };
struct Deep { vector<int> vs[2][3]; int n; int m() const { return n; } };
int main() {
  Pair a; push(a.vs[1], 1); Pair b = a; push(b.vs[1], 2); std::printf("%d %d\n", (int)len(a.vs[1]), (int)len(b.vs[1])); a = b; push(a.vs[1], 4); std::printf("%d %d\n", (int)len(a.vs[1]), (int)len(b.vs[1]));
  Deep d = {}; push(d.vs[1][2], 7); Deep e = d; push(e.vs[1][2], 8); std::printf("%d %d\n", (int)len(d.vs[1][2]), e.vs[1][2][1]);
  std::vector<Pair> ps; ps.push_back(a); ps.push_back(b); ps.push_back(a); Pair &p0 = ps[0]; Pair &p1 = ps[1]; std::printf("%d %d %d\n", (int)len(p0.vs[1]), (int)len(p1.vs[1]), ps[2].n);
  return 0;
}
