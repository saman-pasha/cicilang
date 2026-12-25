extern "C" int printf(const char *, ...);
template <bool B, class T = void> struct EnIf {}; template <class T> struct EnIf<true, T> { using type = T; };
template <class T> struct IsPtr { static constexpr bool value = false; }; template <class T> struct IsPtr<T *> { static constexpr bool value = true; };
template <class T, typename EnIf<IsPtr<T>::value, int>::type = 0> int kind(T) { return 1; }
template <class T, typename EnIf<!IsPtr<T>::value, int>::type = 0> int kind(T) { return 2; }
int main() { int x = 0; printf("%d %d\n", kind(&x), kind(x)); return 0; }
