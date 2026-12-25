// A LAMBDA'S TEMPLATE PARAMETERS, PACKS OF AUTO PARAMETERS AND MEMBERS AT C++17 (1.6.219)
int g(auto x, const auto &y,
      auto *z) { return x; }
template <class T> int h(T t, auto u) { return u; }
struct S { template <class T> int m(T, auto x) { return x; } static int s(auto) { return 1; } S(auto x) {} };
int i(auto... xs) { return sizeof...(xs); }
int j(int (*f)(int), auto x = 1);
auto l = [](auto x, auto y) { return x; };
int main() { int k = 0; auto l2 = [](auto a) { auto l3 = []<class T>(T b, auto c) { return b; }; return l3(a, 1); }; return g(1, 2, &k) + l2(1); }
