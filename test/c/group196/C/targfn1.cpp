template <int... V> struct Table { static constexpr int sum = (V + ... + 0); }; template <unsigned long... I> struct Sq {};
template <unsigned long I> struct A { using type = Table<int(I * I), int(I)>; };
template <class S> struct MkT; template <unsigned long... I> struct MkT<Sq<I...>> { using type = Table<int(I * I)...>; using t2 = Table<int(I)...>; };
template <class F> struct R; template <class T, class U> struct R<T(U)> { static constexpr int k = sizeof(U); }; template <class T> struct X { using type = R<int(T *)>; using t2 = R<int(T)>; };
int main() { return A<3>::type::sum + MkT<Sq<1, 2, 3>>::type::sum + MkT<Sq<1, 2>>::t2::sum + X<char>::type::k + X<char>::t2::k; }
