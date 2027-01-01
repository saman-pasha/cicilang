enum { ONE = 1 };
_Alignas(1) int a;
_Alignas(ONE) int b;
struct S { _Alignas(ONE) int c; };
int main(void) { _Alignas(2) long d = 0; return a + b + (int) d; }
