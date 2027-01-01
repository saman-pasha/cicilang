// ... and a class template's instance, which ends at its first false one
template <class T> struct Tr { static constexpr bool v = false; };
template <class T> struct Cl { static_assert(Tr<T>::v); static_assert(sizeof(T) > 4 && Tr<T>::v, "x"); T t; };
struct Two { static_assert(Tr<int>::v); };
void f3() {
  Cl<char> c; c.t = 'a';
  Cl<long> l;
}
