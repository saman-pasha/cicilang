// the type of an operator over two operands of one type (1.6.196): a comparison's and a logical operator's a bool, a shift's its left
// operand's, a chain's at each of its levels
extern "C" int printf(const char *, ...);
int f(int) { return 1; }
int f(bool) { return 2; }
int f(long) { return 3; }
int f(double) { return 4; }
int f(unsigned) { return 5; }
int f(unsigned long) { return 6; }
template <class T> int g(T) { return sizeof(T); }
int main() {
  int a = 1, b = 2; long l = 3; double d = 4; unsigned u = 5; unsigned long ul = 6; bool t = true; char c = 'c'; short s = 7; float x = 8;
  printf("%d %d %d %d %d %d\n", f(a < b), f(a == a), f(a && b), f(a + b + a * b), f(a | b & a ^ b), f(a << b));
  printf("%d %d %d %d %d %d\n", f(l + l), f(d * d), f(u - u), f(ul % ul), f(l == l), f(d != d));
  printf("%d %d %d %d %d\n", f(t ? a : b), f(t ? l : l), f(t ? d : d), f(t ? u : u), f(t ? a < b : b < a));
  printf("%d %d %d %d\n", g(c + c), g(s * s), g(x + x), g(t ? c : c));
  printf("%d %d %d\n", f(a ? 1 : b ? 2 : l ? 3 : 4), f(a ? 1 : b ? 2 : l ? 3L : 4), f(!a), f(a ? t : t));
  auto z = a ? 1u : b ? 2u : 3u; printf("%d %d\n", f(z), f(a && b && l && d && u));
  return 0;
}
