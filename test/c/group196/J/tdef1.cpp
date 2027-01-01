// errors of a template's own text, of statements that depend on no parameter, though no instance is made
template<class T> int f1(T t) {
  int *p = 5;
  return 0;
}
template<class T> struct M {
  int m1() { char *q = 1.5; return 0; }
  int m3(int k) { const int c = 1; c = 2; return k; }
  void m4() { struct { int a; } s; s + 1; T x = 5; }
};
