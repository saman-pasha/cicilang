#include <compare>
#include <cstdio>
struct P { int a; auto operator<=>(const P &) const = default; };
int main() { std::printf("%d\n", (int)(std::strong_order(P{1}, P{2}) < 0)); return 0; }
