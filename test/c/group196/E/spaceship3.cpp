#include <compare>
enum E { a, b }; enum G { g };
int main() {
  int i = 1; unsigned u = 2; long l = 3; double d = 1.5; float f = 1; bool t = true; char c = 'a'; int *p = &i; const int *q = &i; short s = 2;
  (void)(i <=> u);
  (void)(i <=> l);
  (void)(i <=> d);
  (void)(f <=> d);
  (void)(3 <=> u);
  (void)(-3 <=> u);
  (void)(16777217 <=> f);
  (void)(t <=> i);
  (void)(c <=> i);
  (void)(p <=> q);
  (void)(p <=> nullptr);
  (void)(a <=> g);
  (void)(a <=> i);
  (void)(t <=> t);
  (void)(s <=> u);
  (void)(l <=> f);
  return 0;
}
