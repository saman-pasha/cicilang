extern "C" int printf(const char *, ...);
template <class T> concept Integral = __is_integral(T); template <class T> concept Signed = Integral<T> && (T(-1) < T(0));
template <class T> struct Tr { static constexpr int k = 0; }; template <Integral T> struct Tr<T> { static constexpr int k = 1; }; template <Signed T> struct Tr<T> { static constexpr int k = 2; }; template <class T> requires Integral<T> && (sizeof(T) == 8) struct Tr<T *> { static constexpr int k = 3; };
int main() { printf("%d %d %d %d %d\n", Tr<float>::k, Tr<unsigned>::k, Tr<int>::k, Tr<long *>::k, Tr<int *>::k); }
