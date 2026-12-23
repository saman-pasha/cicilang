int f(void); int a = 0 ? f() : 2; int b = 1 || f(); int c = 0 && f(); int main(void) { return a + b + c - 3; }
