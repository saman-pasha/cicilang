[[deprecated]] int old = 1;
struct S { int a; [[deprecated]] static int sm; };
int f(int k) {
  k = sizeof(old);
  k = sizeof old;
  decltype(old) x = 1;
  k = noexcept(old);
  decltype((old)) y = x;
  k = alignof(old);
  k = sizeof(S::sm);
label:
  old = 3;
lab2: old = 4;
lab3: k = 5;
  old++;
  { k = 1;
  } old = 5;
  if (k) goto label;
  else if (k == 2) goto lab2; else goto lab3;
  return k + y;
}
int g = sizeof(old);
[[deprecated]] int dep() { return sizeof(old); }
struct K { int m() { return sizeof(old) + sizeof(sizeof(old)); } };
template <class T> int tm(T t) { return sizeof(old) + sizeof(t); }
int u = tm(1) + tm(2.0);
int sh(int old) { return sizeof(old); }
#include <typeinfo>
bool ti() { return typeid(old) == typeid(int); }
