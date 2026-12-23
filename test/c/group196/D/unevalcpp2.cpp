#include <typeinfo>
int f(int);
int g(int i) {
  int a = sizeof(i++);
  a += noexcept(i++);
  decltype(i++) q = 1;
  a += alignof(int);
  a += sizeof(i = 2);
  a += noexcept(f(i++));
  decltype(i = 3) r = i;
  a += sizeof(f(i));
  a += typeid(i++) == typeid(int);
  a += sizeof(new int);
  decltype((i++, i)) z = i;
  return a + q + r + z;
}
