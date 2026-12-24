#include <cstdio>
struct T { int v; T(int x = 0) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } ~T() { std::printf("-%d ", v); } operator int() const { return v; } int g() const { return v; } };
int f(const T &t) { return t.v; }
int main() { switch (T(1)) { case 1: std::printf("one "); break; } switch (f(T(2))) { default: std::printf("two "); } switch (T(3).g()) { case 3: { T t(9); std::printf("three "); } } std::printf("|\n"); return 0; }
