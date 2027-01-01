template <class T> struct S { typedef int type; }; template <class T> S<T>::type *f(T t); template <class T> void g(S<T>::type x) {} int main() { }
