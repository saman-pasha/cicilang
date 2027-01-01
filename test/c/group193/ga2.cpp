extern "C" int printf(const char *, ...);
constexpr struct K { int a; constexpr K(int i) : a(i) {} } ks[2][2] = {{K(1), K(2)}, {K(3), K(4)}};
struct Q { int a; Q(int i) : a(i) {} }; Q one[2] = {Q(1), Q(2)}; Q two[1][1] = {{7}}; struct R { Q q; int n; }; int m[2][2] = {{1, 2}, {3, 4}};
int main() { printf("%d %d %d %d %d\n", ks[1][1].a, one[1].a, two[0][0].a, m[1][0], ks[0][1].a); }
