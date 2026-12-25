template <class... T> struct Tup { }; template <class T> struct Bx { };
template <class... T> int n(Tup<Bx<T>...>) { return 1; }
template <class... T> int m(Tup<T *...>) { return sizeof...(T); }
template <class T> int o(Bx<T *>) { return 1; }
int main() { n(Tup<Bx<int>, char>{}); n(Tup<int *>{});
 m(Tup<int *, char>{});
 m(3); o(Bx<int>{}); }
