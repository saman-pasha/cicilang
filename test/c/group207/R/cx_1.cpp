namespace n0 {
int g(int);
constexpr int f(int t) { int k = t; return g(2); }
}
namespace n1 {
int g(int);
constexpr int f(int t) { int k = 0; k = t; return g(2); }
}
namespace n2 {
int g(int);
constexpr int f(int t) { int k = 1; if (k) return g(1); return 2; }
}
namespace n3 {
int g(int);
constexpr int f(int t) { for (int i = 0; i < 3; i++) g(i); return 0; }
constexpr int h(int t) { for (int i = 0; i < t; i++) g(i); return 0; }
constexpr int j(int t) { int k = t; do { g(1); } while (k--); return 0; }
}
int main() { }
