// NULL in a declaration's items over several lines, a default argument and a constructor's initializer (1.6.214)
#include <cstddef>
struct Q { int k;
  Q() : k(NULL) {}
  Q(int) : k{NULL} {}
  int g(int a) { return k = NULL; } };
int df(int a = NULL,
  double d = NULL) { return a; }
int main() { Q q; Q q2(1);
  int v[2] = { NULL };
  auto m = [](int a) { return a + 1; };
  int w = m(NULL);
  int *n = new int(NULL); delete n;
  Q *z = NULL; if (z) w++; z = NULL ? z : NULL;
  return df(); }
