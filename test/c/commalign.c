/* C's comma in an alignment's argument is no integer constant (1.6.184) */
_Alignas((1, 8)) int a2;
struct S { _Alignas((0, 4)) int m; };
int f(void) { _Alignas((2, 4)) int l = 0; return l; }
int __attribute__((aligned((1, 8)))) a6;
