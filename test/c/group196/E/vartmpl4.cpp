template <int N> constexpr int arr[2] = {N, N + 1}; template <class T> constexpr T ta[] = {1, 2, 3}; struct Q { int a, b; }; template <int N> constexpr Q qa[2] = {{N, 1}, {N + 1, 2}}; constexpr Q qq[2] = {{3, 1}, {4, 2}}; struct K { int a; constexpr K(int x) : a(x * 2) {} }; template <int N> constexpr K ka[2] = {N, K(N + 1)}; template <class T> constexpr T sq = T(2) * T(3); template <int N> constexpr Q one = {N, 5}; template <int N> constexpr K kk = N;
static_assert(sizeof(ta<char>) == 3);
static_assert(ta<char>[1] == 2);
static_assert(qq[1].a == 4);
static_assert(qa<3>[1].a == 4);
static_assert(ka<3>[1].a == 8);
static_assert(sq<int> == 6 && sq<double> == 6.0);
static_assert(one<3>.a == 3);
static_assert(kk<3>.a == 6);
