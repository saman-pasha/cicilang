#include <compare>
#include <cstdio>
extern "C" int printf(const char *, ...);
struct V1 { int k; std::strong_ordering operator<=>(int p) const { return k <=> p; } bool operator==(int p) const { return k == p; } };
int go1() { V1 v{3}; printf("%d %d %d %d %d\n", (3 <=> v) == 0, (2 <=> v) < 0, (4 <=> v) > 0, 3 == v, 2 < v); return 0; }
struct V2 { double k; };
std::partial_ordering operator<=>(V2 a, double p) { return a.k <=> p; }
int go2() { V2 v{3}; printf("%d %d %d %d\n", (3.0 <=> v) == 0, (2.0 <=> v) < 0, (4.0 <=> v) > 0, 2.0 < v); return 0; }
struct V3 { int k; int operator<=>(int p) const { return k - p; } };
int go3() { V3 v{3}; printf("%d %d %d\n", (3 <=> v) == 0, (2 <=> v) < 0, (9 <=> v) > 0); return 0; }
struct V4 { int k; auto operator<=>(const V4 &) const = default; };
struct D4 : V4 { int j; };
int go4() { V4 v{3}; D4 d{{4}, 1}; printf("%d %d %d %d\n", (v <=> d) < 0, (d <=> v) > 0, v < d, d >= v); return 0; }
template <class T> struct V5 { T k; template <class U> std::strong_ordering operator<=>(U p) const { return k <=> p; } };
int go5() { V5<int> v{3}; printf("%d %d %d\n", (3 <=> v) == 0, (2 <=> v) < 0, 4 > v); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
}
