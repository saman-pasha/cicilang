#include <typeinfo>
struct A { virtual ~A(); int m() { throw 1; } }; struct B : A { };
int f(int a) {
  if (a > 3)
    throw a;
  try {
    a++;
  } catch (int e) { return e + 1; } catch (const A &x) {
    throw x; } catch (...) {
    throw; }
  auto g = [](int x) { if (x) throw 2; return x; };
  return a + g(0);
}
