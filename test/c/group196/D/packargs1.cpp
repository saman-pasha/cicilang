template <class... Ts, bool F = false> constexpr auto g1() { return sizeof...(Ts); }
template <class... Ts, bool F = false> constexpr int g2() { return sizeof...(Ts); }
template <class... Ts> constexpr int g3() { return sizeof...(Ts); }
static_assert(g3<int, long>() == 2);
static_assert(g2<int, long>() == 2);
static_assert(g1<int, long>() == 2);
static_assert(g1<int>() == 1);
template <int N, class... Ts> constexpr int h(Ts...) { return N; }
static_assert(h<3, int, long>(1, 2) == 3);
int a = h<int, long>(1);
int b = g2<int, 3>();
int c = h<2, int, 5>(1);
template <int... Ns> constexpr int k() { return sizeof...(Ns); }
static_assert(k<1, 2, 3>() == 3);
int d = k<1, int>();
template <template <class> class... Fs> constexpr int l() { return sizeof...(Fs); }
template <class T> struct B { }; static_assert(l<B, B>() == 2);
int e = l<B, int>();
