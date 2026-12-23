#define A(x) x
#define V(x, y, ...) x
#define T(x, y) x y
#if A(1, 2)
#endif
int a = V(1);
int b = V(1, 2);
