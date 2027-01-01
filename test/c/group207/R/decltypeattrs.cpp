template <class T, class U> inline constexpr bool same = __is_same(T, U); template <class T> T &&dv();
template <class T> struct it { T p; __attribute__((__always_inline__)) constexpr it &operator++() { ++p; return *this; } [[gnu::always_inline]] it operator++(int) { it t = *this; ++p; return t; } __attribute__((always_inline)) it self() { return *this; } };
__attribute__((always_inline)) inline it<int> fr() { return {3}; }
template <class T> concept inc = requires(T t) { requires same<decltype(++t), T &>; requires same<decltype(t++), T>; };
template <class T, class U> concept sameas = same<T, U>; template <class T> concept inc2 = requires(T t) { { t++ } -> sameas<T>; { ++t } -> sameas<T &>; };
template <class I> int adv(I i) requires inc<I> { return (++i).p; } int adv(...) { return -1; }
struct pl { __attribute__((always_inline)) pl me() { return *this; } };
int main() { it<int> i{1}; auto a = i.self(); auto b = fr(); return adv(i) + inc2<it<int>> + 10 * same<decltype(i.self()), it<int>> + 20 * same<decltype(fr()), it<int>> + 40 * same<decltype(a), decltype(b)> + 80 * same<decltype(pl().me()), pl>; }
