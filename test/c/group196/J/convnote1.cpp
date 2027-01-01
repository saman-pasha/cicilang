struct V {
  explicit operator int() const { return 0; }
};
struct W {
  explicit operator int() const { return 0; }
  operator int *() const { return 0; }
};
int f(V v, W w) {
  int a = v;
  int b = w;
  double d = v;
  char *p = w;
  return v;
}
int g(W w) { return w; }
int h(int); int i(V v) { return h(v); }
