#define EI(c, m) __attribute__((enable_if(c, m)))
int g4(int x) EI(x > 0, 3);
int g5(int x);
int main(void) { return g5(1); }
