#include <algorithm>
#include <utility>
#include <cstdio>
int max(int a, int b) { return -1; } int min(long a, long b) { return -2; } int swap(int &a, int &b) { return -3; } int swap(long &, long &) { return -4; } template <class T> int min(T a, T b, T c) { return -5; } int max(long, long) { return -6; }
namespace n { int max(int, int) { return -7; } int max(char, char) { return -8; } int f() { return max(1, 2) * 100 + std::max(3, 4) * 10 + ::max(1, 2); } }
int g() { using std::max; return max(5, 6); } int h() { using namespace std; int a = 1, b = 2; std::swap(a, b); return a * 10 + b; }
int main() { int a = 1, b = 2; std::swap(a, b); std::printf("%d %d %d %d %d %d %d %d\n", a, b, std::max(1, 2), std::min(3, 4), max(1, 2), min(1L, 2L), swap(a, b), min(1, 2, 3)); std::printf("%d %d %d %d\n", n::f(), g(), h(), std::max({1, 9, 3})); }
