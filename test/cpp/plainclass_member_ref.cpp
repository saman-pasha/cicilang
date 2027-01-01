struct S { int a; };
struct M { int r(const S &s) { return s.a; } };
int main() {
  M o;
  int i = 3;
  return o.r(i);
}
