struct S { int a; };
struct M { int v(S s) { return s.a; } };
int main() {
  M o;
  return o.v(3);
}
