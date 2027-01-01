namespace std { template <class T> struct tuple_size; template <unsigned long I, class T> struct tuple_element; }
struct T { int a; long b; template <unsigned long I> auto get() const { if constexpr (I == 0) return a; else return b; } };
template <> struct std::tuple_size<T> { static constexpr int value = 2; }; template <> struct std::tuple_element<0, T> { using type = int; }; template <> struct std::tuple_element<1, T> { using type = long; };
int main() { const auto [x, y] = T{1, 2}; int *p = x; return 0; }
