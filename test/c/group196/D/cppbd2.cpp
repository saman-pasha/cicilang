enum class E { x = 2 };
struct C { constexpr operator int() const { return 3; } };
struct D { };
constexpr C cc{};
D dd;
int a3["ab"];
int a4[1.0f + 1];
void k(int a[2.5], int b[E::x]) {
  double d = 2.5; int n = 2; E e = E::x; int *p = 0;
  int l1[d];
  int l2[e];
  int l3[p];
  int l4[n + 0.5];
  static int l5[2.5];
  int (*q)[1.5] = 0;
  int m[2][2.5];
}
typedef int T2[3.5];
template <class T> struct Z { int a[2.5];
 T b[1.5]; };
long double ld[1];
int a6[2.5L];
int a5[-1.5];
int main() { }
