typedef unsigned char u8; typedef struct { u8 r, g, b, a; } rgba;
rgba w1 = { 1.5, 256, 300 };
static const rgba w4[2] = { { 1.5, 256, 300 }, { .b = 2.5, .r = 257 } };
int v1[] = { 5.5, 1e10, 3000000000 };
u8 v4[] = { 256, 5.5f,
            300,
            6.5L, 7e3 };
int a9[] = { 1L << 40, 5.5 }; int b1[] = { 5.5, 1L << 40 };
unsigned b2[] = { -1L, 5.5, 5000000000 }; struct { short s; int i; double d; } b3 = { 70000, 5.5, 1 };
void f(void) { static rgba w3 = { 1.5, 256, 300 }; short a1[] = { 70000, 5.5, 70001 }; }
