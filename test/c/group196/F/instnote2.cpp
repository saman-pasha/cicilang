struct R { int q; }; struct C { typedef int D; typedef int *P; };
template <class T> int f(R r) { typename T::P p = r; return 0; }
int main() { R r; return f<C>(r); }
