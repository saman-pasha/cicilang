template <class T> int f(T) { return 1; }
template <class T> int g() { return 2; }
template <> int f<int>(int) { return 11; }
template <> int f(long) { return 12; }
template <> int g<int>() { return 22; }
template <> inline int g<char>() { return 23; }
template <class T> struct V { int a() { return 5; } };
template <> struct V<int> { int a(); static int s; };
int V<int>::a() { return 55; }
int V<int>::s = 56;


