template <class T> struct Box { T v; }; struct S { int a; }; enum E { e1 }; template <class T, int N> struct Arr { T d[N]; };
template <class T, int N> int f(const Arr<T, N> &, const Arr<T, N> &) { return N; } template <class T> void g(Box<T>, T) {} template <class T> T h(T, Box<T>) { return T(); } template <int N> void k(Arr<int, N>) {} template <class T> void u(Box<const T *>) {}
int main() {
  Arr<int, 2> a; Arr<int, 3> b; Box<S> s; Box<int> i; Box<char *> c; const char *p = "x"; Arr<long, 4> q;
  f(a, a); f(a, b); g(i, 'c'); g(s, S()); g(i, i); h(1, i); h(1.5, i); k(a); k(q); u(c); u(p); g(e1, 1); g(p, 1); k(s);
}
