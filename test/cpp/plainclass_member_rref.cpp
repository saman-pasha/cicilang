struct S { int a; };
struct M { int rr(S &&s) { return s.a; } };
int main() {
  M o;
  return o.rr(3);
}
