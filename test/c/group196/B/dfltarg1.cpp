/* a default argument's conversion at its parameter, never at a call (1.6.196) */
void f(signed char c = 300);
void f2(int a, signed char c = 400, int k = 2.5) {}
struct S { S(signed char c = 500) {} void m(short s = 70000) {} static void sm(int q = 1.5) {} void od(signed char z = 600); };
void S::od(signed char z) {}
void f3(signed char c = 300, bool b = "x", unsigned u = -1);
int main() {
  f();
  f2(1);
  f2(1, 2);
  S s;
  s.m();
  S::sm();
  s.od();
  f3();
  f(300);
}
