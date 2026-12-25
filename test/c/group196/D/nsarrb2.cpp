namespace cd { enum CD { P1, P2 }; struct S { int a; }; typedef int I; }
enum E { A, B };
const cd::CD l1[] = { cd::P1, cd::P2 }; static_assert(sizeof l1 == 8);
constexpr cd::CD l2[] = { cd::P1, cd::P2 }; static_assert(sizeof l2 == 8);
constexpr E l3[] = { A, B }; static_assert(sizeof l3 == 8);
constexpr cd::I l4[] = { 1, 2 }; static_assert(sizeof l4 == 8);
constexpr cd::S l5[] = { {1}, {2} }; static_assert(sizeof l5 == 8);
cd::CD l6[] = { cd::P1, cd::P2 }; static_assert(sizeof l6 == 8);
constexpr E l7[] = { E::A, E::B }; static_assert(sizeof l7 == 8);
int main() { constexpr cd::CD m[] = { cd::P1, cd::P2 }; static_assert(sizeof m == 8); return 0; }
