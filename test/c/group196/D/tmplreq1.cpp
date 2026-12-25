// a false static assertion over a template-id's member: its requirement as clang++ writes it
template <class T> struct Tr { static constexpr bool v = false; static constexpr int n = 3; template <class U> struct In { static constexpr bool w = false; }; };
template <class T> void only(T) { static_assert(Tr<T>::v, "ints only"); }
template <class T, class U> void on2(T, U) { static_assert(Tr<T>::v || Tr<U>::v); static_assert(!Tr<T>::v && Tr<U>::n == 4, "x"); static_assert(Tr<Tr<T>>::v); static_assert(Tr<T *>::v); static_assert(Tr<const U &>::template In<T>::w); }
template <class T> inline constexpr bool vt = false;
template <class T> void on3(T) { static_assert(vt<T>, "vt"); }
void f3() { only('c');
  on2(1, 2.0);
  on3(1L); }
static_assert(Tr<int>::v, "plain"); static_assert(vt<char>);
