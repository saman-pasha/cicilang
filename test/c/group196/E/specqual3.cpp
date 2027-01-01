template <class A, class B> struct Sm { static constexpr bool v = false; }; template <class A> struct Sm<A, A> { static constexpr bool v = true; }; template <class... T> struct Tu {}; typedef decltype(sizeof(0)) sz; template <class T> struct Ac { using type = const T; };
template <class T> struct E; template <> struct E<int> { using type = int; }; template <class T> struct E<const T> { using type = const typename E<T>::type; }; static_assert(Sm<E<const int>::type, const int>::v);
template <sz N, class T> struct Te; template <class H, class... T> struct Te<0, Tu<H, T...>> { using type = H; }; template <sz N, class H, class... T> struct Te<N, Tu<H, T...>> : Te<N - 1, Tu<T...>> {}; template <sz N, class T> struct Te<N, const T> { using type = const typename Te<N, T>::type; };
static_assert(Sm<Te<1, Tu<int, char *>>::type, char *>::v);
static_assert(Sm<Te<0, const Tu<int, char *>>::type, const int>::v);
static_assert(Sm<Te<1, const Tu<int, char *>>::type, char *const>::v);
template <sz N, class T> using Tet = typename Te<N, T>::type; static_assert(Sm<Tet<1, const Tu<int, char *>>, char *const>::v);
template <sz N, class T> struct Tf; template <sz N, class T> struct Tf<N, const T> { typedef const typename Te<N, T>::type type; }; static_assert(Sm<Tf<0, const Tu<int>>::type, const int>::v);
template <sz N, class T> struct Tg; template <sz N, class T> struct Tg<N, const T> { typedef typename Ac<typename Te<N, T>::type>::type type; }; static_assert(Sm<Tg<0, const Tu<int>>::type, const int>::v);
