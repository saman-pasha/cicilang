template <class T, int N> constexpr int cnt(const T (&)[N]) { return N; } struct K { static constexpr int a[] = {1, 2}; static constexpr int n = cnt(a); }; static_assert(K::n == 2);
