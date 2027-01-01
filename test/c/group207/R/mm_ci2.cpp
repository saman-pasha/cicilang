template <class T> T cr(const T &a, const T &b) { return b; }
struct P { int q; };
struct A { void m(int a); void m(const char *b, int); void m(P p) const; void o(int); void o(char, char) const; };
int g(const A c, const A &d) {
  cr("a", "bc");
  c.m(1);
  d.o(1);
  return 0; }
