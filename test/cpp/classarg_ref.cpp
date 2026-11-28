struct S { int a; };
struct T { int b; };
static int f(const S &s) { return s.a; }
int main() {
  T t{1};
  return f(t);
}
