struct S { unsigned long x : 63; unsigned long y : 62; unsigned long z : 61; unsigned long w : 60; long a : 63; long b : 62; long c : 61; long d : 60; };
struct S s1 = {-0x7fffffffffffffffl, -0x7fffffffffffffffl, -0x7fffffffffffffffl, -0x7fffffffffffffffl, -0x7fffffffffffffffl, -0x7fffffffffffffffl, -0x7fffffffffffffffl, -0x7fffffffffffffffl};
