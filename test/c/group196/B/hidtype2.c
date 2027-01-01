typedef int T;
int m(void) { int T = 1; return sizeof(T *); }
int n(void) { int T = 1; return (T)1; }
int m1(void) { int y = 1; return sizeof(y *); }
int n1(void) { int y = 1; return (y)1; }
int n2(int y) { int z = (y)y; return z; }
int n3(int y) { int z = (y *)0; return z; }
int n4(int T) { int z = (T)T; return z; }
struct { int a; } v;
int n5(int T) { v = (T){1}; return 0; }
int n6(int T) { return T; }
int n7(int T) { T; T + 1; { typedef char T; T c = 1; return c; } }
int n8(int a) { extern int T; T *b; return a; }
int n9(int T) { T *b = 0; return T; }
