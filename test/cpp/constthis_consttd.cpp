struct S { int v; int f() { return v; } };
typedef S T;
int main() {
  const T c{1};
  return c.f();
}
