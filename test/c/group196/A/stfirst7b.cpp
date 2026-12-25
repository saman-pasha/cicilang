// (1.6.218) the second unit of stfirst7.cpp, its templates' bodies others
template <class T> static T twice(T);
template <class U> U twice(U a) { return a * 10; }
template <class T, int N> static int cnt(T (&)[N]);
template <class A, int M> int cnt(A (&)[M]) { return -M; }
int other() { int a[4] = {}; return twice(4) + cnt(a); }
