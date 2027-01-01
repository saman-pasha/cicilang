struct S { int v; int f() { return v; } };
typedef S T;
template <class X> int h(X x) {
  const T c{1};
  return c.f() + x;
}
int main() { return h(1); }
