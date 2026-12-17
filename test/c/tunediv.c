/* the tuning CPU (1.6.165; the driver gate): -mtune=atom gives a division the byte division's bypass, as clang's object has it,
   and the default tuning is clang's `generic' */
int f(int a, int b) { return a / b; }
long g(long a, long b) { return a / b; }
void h(int *p) { (*p)++; }
