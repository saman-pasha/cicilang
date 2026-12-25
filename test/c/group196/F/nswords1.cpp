namespace n {
struct A { int j; }; struct B { int *z; B(int, int); }; enum class E { q }; struct D : A { ~D() = delete; int j; D(const D &); };
struct X { X() = delete; X &operator=(const X &) = delete; }; struct Y { const int k; }; struct Z { explicit operator bool() const; }; struct AB { virtual void v() = 0; };
A fa();
void k(B &); void kp(A *); void ki(int);
void h(A &a, const A &ca, B &b, E e, A *p, D &d, Z z) {
  X x;
  Y y;
  if (a) return;
  while (e) { }
  B bb;
  a = 1;
  a = e;
  p = &b;
  B &rb = a;
  A &ra = fa();
  A &rc = ca;
  p->j = a;
  ki(a);
}
void h2(A &a, const A &ca, B &b, E e, A *p, D &d, Z z) {
  switch (a) { }
  a++;
  -a;
  !a;
  *a;
  a[1];
  a < a;
  a += 1;
  delete a;
  AB ab;
  new AB;
  static_cast<int>(a);
  (int) a;
  int i = z;
}
void h3(A &a, const A &ca, B &b, E e, A *p, D &d, Z z) {
  D dd = d;
  a.foo();
  p.j = 1;
  a->j = 1;
  A::nope();
  A aa = {1, 2};
  A ab{e};
  A arr[2] = {1, e};
  e = 1;
  E ee = 1;
  e + 1;
  p = 1;
  p = b;
  A *q = &ca;
}
A h4(B b) { return b; }
A *h5(B *b) { return b; }
}
int main() { }

