struct S { int a; };
struct T { int b; };
struct M { int rr(S &&s) { return s.a; } };
int main() {
  M o;
  return o.rr(T{1});
}
