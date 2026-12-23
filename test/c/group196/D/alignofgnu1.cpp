#include <cstdio>
#define AO(x) alignof(x)
template <class T> int f(T t) { return alignof(t) + alignof(T); }
struct S { int a; double d; int m() { return alignof(d); } char c; };
int x;
enum { E = alignof(x) };
int arr[alignof(x)];
int main() {
  auto l = [](int k) { return (int)alignof(k); };
  S s{1, 2.0, 'c'};
  int n = AO(x);
  printf("%d %d %d %d %d\n", f(1), f(2.0), l(3), s.m(), n + (int)E + (int)sizeof(arr));
  for (int i = 0; i < (int)alignof(i); i++) n++;
  return n == 8 ? 0 : 1;
}
