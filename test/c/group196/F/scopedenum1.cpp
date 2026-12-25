enum class E { a, b }; enum class F : char { x }; enum U { u };
void t(int i, E e, E *pe) {
  (void) -e;
  (void) ~e;
  (void) +e;
  (void) !e;
  (void) (e + 1);
  (void) (e == 1);
  (void) (e == F::x);
  (void) (e < E::b);
  (void) (e | E::b);
  (void) (i ? e : 1);
  (void) (i ? e : F::x);
  (void) (i ? e : E::a);
  (void) (e && i);
  (void) (i || e);
  e++;
  e += 1;
}
