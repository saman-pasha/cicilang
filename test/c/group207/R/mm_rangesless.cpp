#include <functional>
#include <cstdio>
int main() { std::ranges::less l; int a = 1, b = 2; std::printf("%d\n", (int) std::invoke(l, a, b)); }
