struct S { int a; };
struct M { int m(S s) { return s.a; } int m(S s, int k) { return s.a + k; } };
int main() {
  M o;
  return o.m(3);
}
