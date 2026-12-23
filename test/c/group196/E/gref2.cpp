// members and elements through a reference bound statically
#include <cstdio>
struct S { int v; int a[3]; }; S s{5, {1, 2, 3}}; int &r3 = s.v; int &r4 = s.a[2]; int &r6 = r4; int main() { r3++; printf("%d %d %d\n", r3, r4, r6); }
