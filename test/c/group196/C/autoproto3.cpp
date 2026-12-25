// ... and called before their definition (1.6.214)
auto h(int); int g() { return h(1); }
auto h(int x) { return x * 2L; }
struct S { static auto k(int); auto m(); int u() { return k(1); } }; int v() { return S::k(2) + S().m(); }
int main() { return h(2) - 4; }
