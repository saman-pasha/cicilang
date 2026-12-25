#include <stddef.h>
void h(int, char *); void f(int *p, int i, nullptr_t n) {
  int a = nullptr;
  nullptr_t m = 3;
  m = p;
  m = 0;
  m = nullptr;
  m = (void *) 0;
  p = nullptr;
  p = n;
  i = n;
  double d = nullptr;
  bool b = nullptr;
  b = n;
  if (nullptr) return;
  if (n) return;
  if (!nullptr) i = 1;
  i = nullptr == 3;
  i = nullptr == p;
  i = nullptr == nullptr;
  i = n == 0;
  i = nullptr < p;
  i = nullptr + 1;
  i = (int) nullptr;
  p = (int *) nullptr;
  p = i ? nullptr : p;
  h(nullptr, nullptr);
  p = false;
  p = true;
  p = (int) 0;
  int k = *nullptr;
  nullptr = 0;
  i = -nullptr;
  i = nullptr[0];
  i += nullptr;
  nullptr_t z = i;
  struct { int q; } s = nullptr;
}
int g(void) { return nullptr; } char *g2(void) { return nullptr; } nullptr_t g3(void) { return 0; } nullptr_t g4(void) { return 1; } int gi = nullptr; int *gp = nullptr;
