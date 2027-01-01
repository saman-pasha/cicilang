#define O __attribute__((overloadable))
int O f(int *p) { return 1; }
int O f(char *p) { return 2; }
int main(void) { long l = 0; return f(&l); }
