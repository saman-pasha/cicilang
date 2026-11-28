struct S { int a; };
union V { int i; float f; };
static int f(S s) { return s.a; }
int main() {
  V v{1};
  return f(v);
}
