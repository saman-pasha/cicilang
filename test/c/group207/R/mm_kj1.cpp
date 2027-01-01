#include <algorithm>
#include <utility>
#include <cstdio>
int max(int, int) { return -1; } struct S { int v; }; void swap(S &a, S &b) { a.v = 8; b.v = 9; } template <class T> T min(T, T) { return T(-3); }
namespace n { int k(int) { return 1; } int k(long) { return 2; } struct Q { }; int q(Q) { return 5; } } int k(int) { return 3; } int k(long) { return 4; } int q(int) { return 6; }
int g() { using std::max; return max(5, 6); } int g2() { int r = max(1, 2); { using std::max; r = r * 10 + max(3, 4); } return r * 10 + max(5, 6); }
template <class T> void sw(T &a, T &b) { using std::swap; swap(a, b); } int g3() { using std::min; return min(7, 8); }
int g4() { using n::k; return k(1) * 10 + k(1L); } int g5() { int r = k(1); using n::k; return r * 100 + k(1) * 10 + ::k(1L); } int g6() { using ::q; n::Q x; return q(x) + q(1); }
int main() { int a = 1, b = 2; sw(a, b); S s{1}, t{2}; sw(s, t); std::printf("%d%d %d%d %d %d %d %d %d %d\n", a, b, s.v, t.v, g(), g2(), g3(), g4(), g5(), g6()); }
