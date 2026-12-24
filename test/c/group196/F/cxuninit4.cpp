enum E { A, B, C };
constexpr int nr(E e) {
  switch (e) { case A: return 1; case B: return 2; case C: return 3; }
}
static_assert(nr(B) == 2);
constexpr int x6 = nr((E)3);
