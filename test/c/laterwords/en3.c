int f(void);
enum { B = 1, A = (1, 2) + f() };
int main(void) { return 0; }
