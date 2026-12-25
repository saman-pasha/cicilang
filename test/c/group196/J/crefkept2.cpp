// a reference to a const pointer over an array and one to a const bool over a pointer: globals, statics, a member, a default argument and a list
#include <initializer_list>
extern "C" int printf(const char *, ...);
int arr[2] = { 8, 9 }; int *p = arr; const bool &g3 = p; int *const &g4 = arr; const double &g5 = 3; const long &g6 = arr[1];
struct A { const int *const &q; };
const bool &rb(int *x) { static bool k; k = x; return k; } int f(int *const &q = arr) { return q[1]; }
int main() { A a = { arr }; static const bool &sb = p; static int *const &sq = arr;
  printf("%d %d %g %ld\n", g3, *g4, g5, g6); printf("%d %d %d\n", 1, a.q[1], rb(p)); printf("%d %d %d\n", sb, sq[1], f());
  int l[2] = { 1, 2 }; for (int *const &z : { l, arr }) printf("%d ", z[0]); printf("\n"); }
