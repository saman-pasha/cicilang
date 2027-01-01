template <int N> constexpr int k = 10 / N; int g() { return k<2> + k<0>; }
