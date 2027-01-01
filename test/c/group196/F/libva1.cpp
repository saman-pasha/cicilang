#include <varlib.h>
extern "C" int printf(const char *, ...);
int main() { int (*p)(int, ...) = &Var::sum; int (*q)(int, ...) = Var::sum; printf("%d %d %d\n", p(3, 1, 2, 3), q(2, 5, 6), Var::sum(2, 7, 8)); return 0; }
