struct S { int v; int f() { return v; } };
template <class X> int h(X x) {
  const S c{1};
  return c.f();
}
template <class X> int h2(X x) {
  const S c{1};
  int y = c.f();
  return y;
}
template <class X> int h3(X x) {
  const S c{1};
  int y = c.f() + x;
  return y;
}
template <class X> int h4(X x) {
  const S c{1};
  c.f();
  return c.v = 5;
}
int main() { return h(1) + h2(1) + h3(1) + h4(1); }
