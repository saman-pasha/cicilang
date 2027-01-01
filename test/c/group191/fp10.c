typedef double real;
real g;
int k(real *g) { real *h = g; return h != g; }
int main(void) { real r = 0; return k(&r); }
