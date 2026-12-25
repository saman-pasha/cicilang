// a null pointer constant for a parameter whose type deduces nothing, and for one that does (1.6.218)
template <class T> int t(T, typename T::type *) { return 1; } template <class T> int o(T *, T) { return 1; } template <class T> int o(long, T) { return 2; }
template <class T> struct I { using type = T; }; template <class T> int u(T, const typename I<T>::type *, int) { return 4; } struct H { using type = int; };
int main() { int x = 0; return t(H{}, &x) + t(H(), nullptr) + t(H(), 0) + o(0, 2) + o(&x, 2) + u(3, nullptr, 1) + u(3, 0, 1) - 14; }
