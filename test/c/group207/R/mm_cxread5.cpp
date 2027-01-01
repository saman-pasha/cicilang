struct R { int *p; }; int g[2]; int g2 = 1;
struct S { int *p; int v; }; constexpr int *p = &g[1]; constexpr int v = *p;
int main() { return 0; }
