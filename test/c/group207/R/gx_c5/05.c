struct S { unsigned long x : 63; unsigned long y : 62; unsigned long z : 61; unsigned long w : 60; long a : 63; long b : 62; long c : 61; long d : 60; };
struct S s1 = {-0x4000000000000001, -0x2000000000000001, -0x1000000000000001, -0x0800000000000001, -0x4000000000000001, -0x2000000000000001, -0x1000000000000001, -0x0800000000000001};
void f(struct S *p) { p->x = -0x4000000000000001; p->a = 0x4000000000000000; p->b = 0x4000000000000000; p->x = ~0ul; p->a = ~0ul; p->y = ~0l; p->x = 1ul << 63; }
