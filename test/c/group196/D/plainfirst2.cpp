template <class T> struct W { T *t; };
template <class T> int j(W<T> p, T v) { return 1; }
int j(W<const int>, double) { return 0; }
template <class T> int e(W<T> p, T *v) { return 1; }
extern "C" { int e(W<int> p, double d) { return p.t ? 1 : (int) d - 2; } }
int main() { W<const int> w; W<int> u = { 0 }; int x = 3; return j(w, 2) + e(u, 2.5) + e(u, &x) - 1; }
