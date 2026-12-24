int first() { return 1 2; }
#include <stddef.h>
typedef int word;
using num = int;
int g() { int s = 0; for (size_t k = 0; k < 3; k++) s++; return s 1; }
int h() { int s = 0; for (word k = 0; k < 3; k++) s++; for (num k = 0; k < 3; k++) s++; return s 1; }
template <class T, typename U> int t(T a, U b) { T x = a; for (T k = 0; k < x; k++) x--; U y = b; for (U m = 0; m < y; m++) y--; return x 1; }
struct S { typedef int in; int f() { int s = 0; for (in k = 0; k < 3; k++) s++; return s 1; } };
int main() { return 0; }
