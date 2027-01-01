#include <cstring>
const double d = 2.5; int i = 4;
int a[(int)d]; extern int b[(int)d + 1]; typedef int T[(int)d]; T t;
int c[strlen("abc")] = { 1, 2, 3 };
struct S { static int m[strlen("ab")]; };
int z[2][strlen("abc")];
int *p[strlen("abc")];
namespace n { int q[strlen("abcd")]; }
int e[strlen("")];
int f[-strlen("a")];
int main() { return 0; }
