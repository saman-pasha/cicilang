#include <cstdio>
int g = 5;
int main() { static constexpr int &&q = static_cast<int &&>(g); q += 1; printf("%d\n", g); }
