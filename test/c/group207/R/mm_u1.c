typedef int T;
int m(void) { int T = 1; return sizeof(T *); }
int n(void) { int T = 1; return (T)1; }
int m1(void) { int y = 1; return sizeof(y *); }
int n1(void) { int y = 1; return (y)1; }
int n2(int y) { int z = (y)y; return z; }
int n3(int y) { int z = (y *)0; return z; }
int n4(int T) { int z = (T)T; return z; }
