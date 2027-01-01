// undeclared names in an enumerator, an assertion, a designator, a bound and a case (1.6.196)
enum E { A = zz, B, C = 1 / 0 };
static int s = sizeof(zz);
_Static_assert(yy == 1, "a");
_Static_assert(1 == 2, "b");
int t[3] = { [zz] = 1, [5] = 2 };
int main(void) { int a[n]; switch (1) { case qq: break; } return A + B; }
