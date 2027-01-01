// ... of a lambda's parameter, and the conversions of a noexcept's operand (1.6.214)
void f() {
  auto l = [](signed char c,
              float z = 16777217) { return c; };
  l(300);
  l(4);
  auto m = [](int q = 1 << 34) { return q; };
  m();
}
int g(signed char);
bool a = noexcept(g(300));
decltype(g(400)) z = 0;
int s = sizeof(g(500));
void k() { bool b = noexcept(g(301)); (void)b; int t = sizeof(g(501)); (void)t; }
int over(int); int over(signed char, int); 
int o = over(300, 2);
bool oo = noexcept(over(300, 2));
