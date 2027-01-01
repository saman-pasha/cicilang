// what an initializer never evaluates is said no word of
int x1 = 0 && 1 / 0, x2 = 1 ? 2 : 1 / 0; int x3 = 1 || 5 % 0; int f3(void) { static int x = 0 && 1 / 0; return x + x1 + x2 + x3; }
int f4(int n) { int d[1 ? n : 1 / 0]; return sizeof d > 1; }
int main(void) { return f3() == 4 && f4(3) ? 0 : 1; }
