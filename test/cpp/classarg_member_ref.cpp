struct S { int a; };
struct T { int b; };
struct M { int r(const S &s) { return s.a; } };
int main() {
  T t{1};
  M o;
  return o.r(t);
}
