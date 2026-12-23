/* a tag that an expression's type name defines (1.6.203): a second definition of it in its scope */
int v = sizeof(struct s { int a; }); struct s { int b; };
int w = sizeof(enum e { A, B }); int A;
int main(void) { int q = (int)sizeof(struct t { int a; }); struct t { char b; } z; int C = sizeof(enum { D, E2 }); int D = 3; z.b = 1; return q + z.b + D + C; }
struct s1 { int a; };
struct s2 { int b; };
int g(void) { typedef struct tt { int a; } T; { int k = sizeof(struct tt { char b; }); T t = { 1 }; return k + t.a; } }
int arr[sizeof(struct u { int a; })]; struct u { int b; };
_Static_assert(sizeof(struct w { int a; }) == 4, "w"); struct w { int b; };
int m1(void) { for (int i = sizeof(struct r { int a; }); i < 5; i++) { struct r { char c; } q = { 1 }; i += q.c; } struct r { int b; } m = { 2 }; return m.b + __alignof__(struct al { int a; }) + (int){ sizeof(struct al { int b; }) }; }
