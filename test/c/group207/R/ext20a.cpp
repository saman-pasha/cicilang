// AUTO PARAMETERS AT C++17 (1.6.219)
int g(auto x) { return x; }
int g2(auto x, auto y);
int g3(const auto &x, int k = 1);
struct S { int m(auto x) { return x; } };
auto l = [](auto x) { return x; };
int main() { return g(1); }
