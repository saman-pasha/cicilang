// A PARENTHESIZED AGGREGATE BELOW C++20 (1.6.207): no constructor takes the values, with clang++'s three implicit candidates; the
// error was lost to `not lowered yet: statement'
struct B { int a; double b; };
struct Q { int a; int b[2]; };
int main() {
  B b(1, 2.5);
  B c(1);
  Q q(3, {4, 5});
  return b.a + c.a + q.a;
}
