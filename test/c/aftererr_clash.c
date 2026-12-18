/* an error that ends the lowering between two bodies that end with no value: the first's word before the error, the second's
   none, as clang's -- the word of the first was said after the error from 1.6.167 to 1.6.172 (1.6.173), for the driver gate */
int g(int a) { if (a) return 1; }
int k(void) { return (int)strtol("1", 0, 10); }
int m(int a) { if (a) return 1; }
