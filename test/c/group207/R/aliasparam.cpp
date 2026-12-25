extern "C" int printf(const char *, ...);
template <class T> struct ts; template <class... T> struct tup {}; template <int I> struct ic { static constexpr int value = I; };
template <class T> struct isv { static constexpr bool value = false; }; template <class T> struct isv<volatile T> { static constexpr bool value = true; };
template <bool B, class T = void> struct eif {}; template <class T> struct eif<true, T> { typedef T type; }; template <bool B, class T = void> using eif_t = typename eif<B, T>::type;
template <class T, class...> using en = T;
template <class T> struct ts<en<const T, eif_t<!isv<T>::value>, decltype(ts<T>::value)>> : public ic<ts<T>::value> {};
template <class... T> struct ts<tup<T...>> : ic<sizeof...(T)> {};
template <class T> constexpr auto has(int) -> decltype(ts<T>::value, true) { return true; } template <class T> constexpr bool has(long) { return false; }
template <class T, class = void> struct k { static constexpr int value = 0; }; template <class T> struct k<en<T *>> { static constexpr int value = 1; }; template <class T> struct k<en<T &, int>> { static constexpr int value = 2; };
template <class T> struct z { static constexpr int value = 0; }; template <class T> struct z<en<const T, eif_t<(sizeof(T) > 2)>>> { static constexpr int value = 1; };
int main() { printf("%d %d %d\n", z<const char>::value, z<const int>::value, z<int>::value);
  printf("%d %d %d %d %d\n", ts<const tup<int, long>>::value, ts<tup<int>>::value, has<const tup<int>>(1), has<const int>(1), has<const volatile tup<int>>(1));
  printf("%d %d %d\n", k<int>::value, k<int *>::value, k<int &>::value); }
