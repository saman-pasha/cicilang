enum class E { a, b }; enum class F : char { x }; enum U { u };
void s(int i, E e, int *p, int ar[3]) {
  (void) ar[e];
  (void) (p + e);
  switch (e) { case 0: break; case E::a: case E::b: break; }
  switch (i) { case E::a: break; }
  (void) (e << 1);
  (void) (e, 1);
  int b[E::b];
  i = e;
  i += e;
  bool c = e;
  bool d(e);
  bool f = static_cast<bool>(e);
  (void) (e == nullptr);
  (void) (e * 2.0);
  (void) (e ? 1 : 2);
  (void) (u + e);
}
