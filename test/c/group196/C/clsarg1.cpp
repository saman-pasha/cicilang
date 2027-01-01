struct S { int v; }; struct T { int w; }; union V { int a; float b; };
struct K { K(S s) : n(s.v) {} int n; };
int f(S s) { return s.v; }
int f1(const S &s) { return s.v; }
int f2(S s, int k);
int main() {
  T t = {1}; V v = {2};
  f(t);
  f1(t);
  f(v);
  f2(t, 1);
  K k(t);
  (void)K(t);
  return 0;
}
