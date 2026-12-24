template <class T> T twice(T x, T (^g)(T)) { return g(g(x)); }
int g() { return twice(5, ^(int x) { return x * 3; }); }
