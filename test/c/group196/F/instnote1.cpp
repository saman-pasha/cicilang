struct R { int q; }; struct C { typedef int D; typedef int *P; };
template <class T> int f(T t, R r) { typename T::P p = r; typename T::D d = r; return 0; }
int main() { R r; C c; typename C::P p = r; typename C::P q = 1; return f(c, r); }
