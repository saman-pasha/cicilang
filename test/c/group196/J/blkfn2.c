// a block's declarations of functions and objects held to one another, across the functions of the file
void f(void) { int g(void); }
void h(void) { float g(void); }
void k(void) { int m(void); { long m(void); } }
char *g(void);
int m(void);
int q(void) { extern int z; return z; }
void r(void) { extern float z; }
long z;
