#include <cstdio>
int g = 5;
constexpr int &&rr = static_cast<int &&>(g);
int main() { rr = 6; static constexpr int &&q = static_cast<int &&>(g); q += 1; printf("%d\n", g); }
