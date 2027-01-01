struct O { struct In { int k; }; typedef In *IP; enum E { e1 }; void f(In *); void g(IP); void h(E); In *m; IP n; };
void m(O o) {
  o.f(1);
  o.g(2);
  o.h(3);
  o.m = 4;
  o.n = 5;
  O::In i = 6;
  O::IP j = 7;
  O::E e = 8; }
void O::f(In *p) {
  p = 1;
  In q = 2;
  IP r = 3;
  E e = 4;
  h(5); }
