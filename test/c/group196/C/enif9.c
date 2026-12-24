#define EI(c, m) __attribute__((enable_if(c, m)))
enum { K = 3 };
int g4(int x) EI(x > K, "a");
int g5(int x) EI(y > 0, "m");
int main(void) { return g4(9); }
