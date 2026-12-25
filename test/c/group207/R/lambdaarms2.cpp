struct nul { int k; constexpr explicit nul(int x) : k(x) {} };
constexpr nul nullo{1};
struct O { bool h; int v; O(nul) : h(false), v(0) {} O(int x) : h(true), v(x) {} };
int main() { auto f = [](int x) { if (x < 0) return 1; return x > 2 ? O(x * 2) : nullo; }; return f(1); }
