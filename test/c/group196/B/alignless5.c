_Alignas(4) char x;
__attribute__((aligned(4))) double g;
double k __attribute__((aligned(4)));
struct S { int __attribute__((aligned(2))) a; _Alignas(2) char c; short s __attribute__((aligned(1))); };
_Alignas(3) int p3;
int __attribute__((aligned(4))) *q;
