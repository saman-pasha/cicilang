template <class T> struct W { T *t; };
template <class T> int j(W<T> p, T *v) { return 1; }
int j(W<int>, double) { return 0; }
int main() { W<int> w; return j(w, 2.5); }
