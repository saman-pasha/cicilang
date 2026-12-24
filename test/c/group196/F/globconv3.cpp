extern "C" int printf(const char *, ...);
struct S { int v; constexpr operator int() const { return v; } operator double() { return v + .5; } };
struct T : S { };
constexpr S k{4};
constexpr int a = k;
const S s{5}; int b = s;
S m{6}; int c = m; double d = m; T t{{7}}; int e = t; long f = k;
struct Q { template <class U> operator U() const { return 9; } }; int g = Q{}; Q q; int h = q;
bool bb = m; 
int main() { printf("%d %d %d %g %d %ld %d %d %d\n", a, b, c, d, e, f, g, h, bb); }
