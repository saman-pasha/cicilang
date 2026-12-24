/* a shift as a truth value in the constants that the read folds (1.6.214) */
enum { A = 1 && (1 << 6) };
enum { B = (1 << 7) ? 1 : 2 };
enum { C = !(1 << 3) };
struct S1 { int b : (1 << 3) ? 3 : 4; };
struct S2 { int b : 1 && (1 << 4); };
struct S3 { int b : !!(1 << 4); };
_Static_assert(1 && (1 << 4), "x");
_Static_assert((1 << 4) ? 1 : 0, "x");
_Static_assert(!!(1 << 4), "x");
_Static_assert(1 << 4, "x");
int a1[(1 << 4) ? 2 : 3];
int f(int k) { switch (k) { case (1 << 4) ? 5 : 6: return 1;
  case 1 && (1 << 4): return 2; case !(1 << 3): return 3; } return 0; }
_Alignas((1 << 3) ? 8 : 4) int al;
enum { X9 = 1 && (1 << 6), Y = (1 << 7) ? 1 : 2 };
int arr9[1 && (1 << 4)];
enum { Z = !(0 << 3), Z2 = (1 << 2) + 1, Z3 = !(1 ? 2 : 3) }; int g(void) { enum { L = 1 && (1 << 4) }; return L; }
struct B9 { int b : (1 << 3) ? 3 : 4; }; _Static_assert(1 && (1 << 4), "x");
int gi = 1 && (1 << 5); static int gj = !(1 << 2);
