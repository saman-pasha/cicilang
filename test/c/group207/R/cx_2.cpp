namespace n0 {
int g(int);
constexpr int f(int t) { int k = t + 1; return g(k); }
}
namespace n1 {
int g(int);
constexpr int f(int t) { int k = t; if (k) return 1; return g(2); }
}
namespace n2 {
int g(int);
constexpr int f(int t) { int a[2] = {t, 1};
a[1]++; return g(a[1]); }
}
namespace n3 {
struct S { int v;
constexpr S(int a) : v(a) {} };
int g(int);
constexpr int f(int t) { S s(t); return g(s.v); }
constexpr int h(int t) { S s(t); return s.v / 0; }
}
int main() { }
