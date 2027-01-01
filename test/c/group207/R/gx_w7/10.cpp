template <int N> struct Q { static constexpr int k = 10 / N; }; int g() { return Q<2>::k + Q<0>::k; }
