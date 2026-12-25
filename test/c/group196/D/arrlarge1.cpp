int a[1ul << 62];
char b[1ul << 60];
template <class T> struct A { T a[1ul << 61]; }; template <class T, unsigned long N> struct B { T a[N]; };
int f(int a[1ul << 62]) { return nope; }
