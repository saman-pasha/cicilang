int f();
int a = (f(), 1, 2);
struct S { int v; S(int x) : v(x) {} ~S() {} };
int g(int i) { (i, 2); return i; }
S s1((1, 2)), s2{f() ? (3, 4) : 5};
char c1 = f() ? 300 : 1;
char c2 = 400;
int h(int i) {
  int q = 1 << 40;
  i == 3;
  return q;
}
namespace n {
int z = (f() == 1, 3);
int w(int i) { (i, 2); return 1; }
int z2 = (z == 4, f());
}
int main() { return 0; }
int f() { return 1; }
