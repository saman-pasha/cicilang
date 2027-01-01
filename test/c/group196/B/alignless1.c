_Alignas(1) int b;
_Alignas(2) double d;
_Alignas(4) int e;
_Alignas(0) int z;
struct S { _Alignas(1) int a; char c; };
_Alignas(char) long l;
int f(void) { _Alignas(2) int k = 0; return k; }
_Alignas(8) _Alignas(2) long m;
_Alignas(2) _Alignas(4) long n;
_Alignas(2) char ok;
