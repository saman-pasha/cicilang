// ... of a class template's instance
template <class T, int N> struct S { static_assert((sizeof(T)) == (N), "size"); static_assert((N * 2) == 6); T t; };
S<char, 3> s; template <class T> struct R { static_assert(sizeof(T) == 4, "size"); T t; }; R<char> r;
