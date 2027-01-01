// a lambda's, a function's and a member's deduced result whose first return is a handler's (1.6.218)
extern "C" int printf(const char *, ...);
struct Err { int code; double v; };
int thrower(int n) { if (n > 2) throw n; if (n == 1) throw Err{7, 1.5}; return n; }
auto h(int n) { try { thrower(n); } catch (const Err &x) { return x.v; } catch (...) { return 2.5; } return 0.25; }
struct M { int k; auto get(int n) { try { thrower(n); } catch (Err x) { return x.code + k; } catch (int e) { return e; } return k; } };
template <class T> auto tp(T n) { try { thrower(n); } catch (T e) { return e + 1; } return n; }
int main() {
  auto f = [](int n) { try { return thrower(n); } catch (int e) { return e; } catch (const Err &e) { return e.code; } };
  printf("%d %d %d\n", f(0), f(1), f(5));
  auto g = [](int n) { try { try { thrower(n); } catch (int e) { return e * 2; } } catch (Err &e) { return e.code * 3; } return 0; };
  printf("%d %d %d\n", g(0), g(9), g(1));
  M m{40}; printf("%g %g %g %d %d %d %d\n", h(0), h(1), h(8), m.get(0), m.get(1), m.get(6), tp(11));
}
