#define A(x) x
int f(void) { return A(1, 2); }
int main(void) { return f(); }
