struct R { int q; }; struct C { typedef int D; typedef int *P; };
template <class T> int f(R r) { typename T::P p = 1; return 0; }
int main() { R r; C::P a = 1; return f<C>(r); }
