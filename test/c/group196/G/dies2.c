int f(void) { struct loc { int in; } lc = {1}; typedef long lt; lt z = 2; enum { X = 1 } e = X; { struct loc { char c; } l2 = {2}; typedef char lt; lt q = 3; z += l2.c + q; } return lc.in + z + e; }
typedef struct S S; struct S { int a; }; S gs;
long g(void) { typedef char *lt; lt z = 0; return !z; }
struct A { struct B { int z; } b; union { int i; } u; enum K { K1 } k; };
struct A ga;
