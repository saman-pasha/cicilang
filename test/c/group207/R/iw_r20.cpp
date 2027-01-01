#include <algorithm>
#include <array>
#include <utility>
#include <variant>
#include <vector>
extern "C" int printf(const char *, ...);
static int cc1, mc1, ca1, ma1; struct C1 { int k1 = 0; C1(int x1) : k1(x1) {} C1(const C1 &o1) : k1(o1.k1) { ++cc1; } C1(C1 &&o1) : k1(o1.k1) { ++mc1; } C1 &operator=(const C1 &o1) { k1 = o1.k1; ++ca1; return *this; } C1 &operator=(C1 &&o1) { k1 = o1.k1; ++ma1; return *this; } bool operator<(const C1 &o1) const { return k1 < o1.k1; } }; void p1(const char *n1) { printf("%s %d %d %d %d\n", n1, cc1, mc1, ca1, ma1); cc1 = mc1 = ca1 = ma1 = 0; }
int go1() { using A1 = std::array<C1, 2>; std::vector<A1> v1; v1.reserve(3); v1.push_back(A1{3, 4}); v1.push_back(A1{1, 2}); p1("push"); v1.push_back(v1[0]); p1("pushl"); v1.push_back(A1{0, 1}); p1("grow"); std::swap(v1[0], v1[1]); p1("swap"); auto w1 = v1; p1("vcopy"); w1 = v1; p1("vasg"); std::sort(v1.begin(), v1.end()); printf("%d\n", v1[0][0].k1); v1.erase(v1.begin()); p1("erase"); v1[0] = v1[1]; p1("asg"); std::pair<A1, int> q1{A1{1, 2}, 3}, r1 = q1; p1("pair"); r1 = q1; p1("pasg"); return 0; }
static int cc2, mc2, ca2, ma2; struct C2 { int k2 = 0; C2(int x2) : k2(x2) {} C2(const C2 &o2) : k2(o2.k2) { ++cc2; } C2(C2 &&o2) : k2(o2.k2) { ++mc2; } C2 &operator=(const C2 &o2) { k2 = o2.k2; ++ca2; return *this; } C2 &operator=(C2 &&o2) { k2 = o2.k2; ++ma2; return *this; } }; void p2(const char *n2) { printf("%s %d %d %d %d\n", n2, cc2, mc2, ca2, ma2); cc2 = mc2 = ca2 = ma2 = 0; }
int go2() { using V2 = std::variant<int, C2>; std::vector<V2> v2; v2.reserve(2); v2.push_back(C2(3)); v2.push_back(4); p2("push"); v2.push_back(v2[0]); p2("grow"); std::swap(v2[0], v2[1]); p2("swap"); auto w2 = v2; p2("vcopy"); w2 = v2; p2("vasg"); v2.erase(v2.begin()); p2("erase"); v2[0].emplace<1>(5); p2("empl"); v2[0] = 7; p2("conv"); V2 x2 = v2[0]; x2 = std::move(v2[1]); p2("asg"); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
}
