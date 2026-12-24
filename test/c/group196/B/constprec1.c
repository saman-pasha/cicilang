/* an operator's and a conditional's precedence in the constants that the read folds (1.6.196) */
int x = 2 & 3 == 3;
enum { E = 2 & 3 == 3 };
int arr[2 | 3 == 3];
struct S { int b : 1 | 1 == 1; };
int f(int k) { static int y = 2 & 3 == 3; int loc[2 | 3 == 3]; switch (k) { case 2 | 3 == 2: return 1; } enum { F = 2 & 3 == 3 }; return sizeof(loc) + y + F; }
_Static_assert(2 | 3 == 3, "");
enum { K = 2, F1 = 1 << 2 + 1,
  G = 2 | K == 3,
  H = 1 + !K ? 2 : 3,
  I = 1 << K - 1, J = 3 - 1 << 1 };
int m[2 | K == 3];
int x1 = 1 + !K ? 2 : 3;
int t[] = {
  1 | K == 2,
  2,
  3 & K == 2, 1 << K + 1
};
struct R { int a, b; } r = { 1 | K == 2, 4 };
struct S1 { int b : 1 | 1 == 1; };
int f1(int k) {
  static int y = 2 & 3 == 3;
  int loc[2 | 3 == 3];
  int u[] = { k | k == 2,
    k & k == 2 };
  switch (k) { case 2 | 3 == 2: return 1; case (1 << 2 + 1): return 2; }
  enum { F1 = 2 & 3 == 3 };
  static int z[] = { 1 | K == 2 };
  return sizeof(loc) + y + F1 + u[0] + z[0];
}
_Static_assert(2 | 3 == 3, "");
int x2 = 2 + !0 ? 1 : 2;
enum { E2 = 2 + !0 ? 1 : 2 };
int arr2[2 - !0 ? 1 : 2];
int o1 = 1 << 2 + 1,
  o2 = 1 << 3 + 1;
