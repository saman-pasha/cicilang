// ... beside an error of the file and an instance (1.6.214)
template <class T> int f1(T t) { signed char c = 300; return c; }
int k = nosuch;
template <class T> int f2(T t) { int x = "a"; return x; }
int main() { return f1(2) + undecl(3); }
template <class T> struct A { T t; int m() { int *p = 2.5; return 0; } }; int u() { A<int> a = {}; return a.m() + f2(1); }
