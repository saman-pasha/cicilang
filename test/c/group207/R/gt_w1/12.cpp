template <class A, class B> struct X { static const int v = 0; }; template <class T, class U> struct X<T, U *>; template <class V, class W> struct X<V, W *>; X<int, int *> *p; int b = sizeof(p);
