#define A() 1
int f(void) { return A(2); }
int main(void) { return f(); }
