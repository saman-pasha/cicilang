// a name whose declaration is refused says nothing in the later statements (1.6.196)
struct A { int v; };
int f(A);
int f(int, int);
int main() {
  auto x = nosuch;
  auto y = f(x);
  int z = f(x, y) + x.v;
  f(y);
  z = q1;
  auto &[a, b] = nothere;
  a = b + 1;
  return z + q2;
}
