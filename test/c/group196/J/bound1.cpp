// C++'s bound is a converted constant expression of size_t: a floating one, a pointer, a class, a scoped enumeration and nullptr are none
struct C { int a; }; struct N { constexpr operator int() const { return 2; } }; enum E { A = 2 }; enum class F { X = 2 }; constexpr double cd = 2.0; constexpr N cn;
double d; int *p; C c; int gi;
int a1[d];
int a2[cd];
int a3[p];
int a4[c];
int a5[F::X];
int a6["ab"];
int a7[nullptr];
int a8[A];
int a9[cn];
int b1[true];
int b2['a'];
int b3[2.0f];
int b4[-1.5];
int b5[gi];
int f() {
  int a1[d];
  int a2[cd];
  int a3[p];
  int a4[c];
  int a5[F::X];
  int a6[1.5 + 1];
  int a7[nullptr];
  int a9[cn];
  int c1[(int)2.5];
  int *q2 = new int[d];
  return sizeof(int[2.5]);
}
struct M { int m1[1.5]; int m2[A]; int m3[F::X]; };
typedef int td[2.5];
