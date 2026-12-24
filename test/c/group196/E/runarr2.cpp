extern "C" int printf(const char *, ...);
int two() { printf("t "); return 2; } struct P { int x, y; }; struct D { int a; ~D() { printf("~%d ", a); } }; struct S { int v; S(int x) : v(x) { printf("+%d ", v); } ~S() { printf("-%d ", v); } };
int f(int i) { static int a[3] = {two(), i}; static int l[2][2] = {{1, two()}, {two()}}; static P p[2] = {{i, two()}, {3}}; static const char *n[] = {"a", i ? "b" : "c"}; static D d[2] = {{two()}, {i}}; static S s[2] = {two(), S(i)}; static double t[2] = {i / 2.0, 1}; a[2]++; return a[0] + a[1] * 10 + l[1][0] + p[0].y + p[1].x + n[1][0] + d[1].a + s[1].v + (int)t[1] + a[2]; }
struct K { int g(int i) { static int t[] = {k, i, two()}; return t[0] + t[1] + t[2] + (int)(sizeof t); } int k; };
template <class T> T h(T x) { static T t[2] = {x, T(two())}; t[1] += x; return t[0] + t[1]; }
int main() { printf("%d\n", f(3)); printf("%d\n", f(4)); K k = {7}; printf("%d\n", k.g(1)); printf("%d\n", k.g(2)); printf("%d %g\n", h(3), h(2.5)); printf("%d\n", h(4)); }
