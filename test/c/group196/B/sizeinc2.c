struct U;
int a[2] = { sizeof(struct U) };
struct S { int a; } s = { .a = sizeof(struct U) + 1 };
int *p = (int *)sizeof(struct U);
enum E { e = sizeof(struct U) };
_Static_assert(sizeof(struct U) == 4, "x");
int t(void) { static int z = sizeof(struct U); return z; }
