typedef unsigned uint_t;
int m(void) { foo_t x = 1; return x; }
int m2(void) { foo_t x; x = 2; return x; }
int m3(void) { uint_d x = 1; return x; }
int m4(void) { uint_d x; x = 1; return x; }
int m5(void) { uint_d *x = 0; return *x; }
int m6(uint_d x) { return x; }
uint_d gg; int m7(void) { return gg; }
