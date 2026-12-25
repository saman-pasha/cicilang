struct S { int a; }; struct B { int b; }; struct D : B { int d; }; enum E { e0 }; enum class F { f0 };
void u(int i, int *pi, E e, F f, int S::*pm) {
  (void) (F) pi;
  (void) (int S::*) i;
  (void) int(pi);
  5 = 6;
  i + 1 = 3;
  -i = 3;
  &i = 0;
  i++ = 4;
  (i ? 1 : 2) = 3;
  'a' = 'b';
  e0 = e;
  sizeof i = 3;
  !i = 1;
  5 += 6;
  i + 1 += 3;
  ++5;
  -i--;
}
