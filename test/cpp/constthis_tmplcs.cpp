struct S { int v; int f() { return v; } };
typedef const S CS;
template <class X> int h(X x) {
  CS c{1};
  return c.f() + x;
}
int main() { return h(1); }
