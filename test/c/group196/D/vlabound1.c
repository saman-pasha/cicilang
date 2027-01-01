int f(int i) { int r = sizeof(int[i = 2]); return r + i; }
int g(int i) { int r = sizeof(int[i++]); return r + i; }
int h(int i) { __typeof__(i || 1) q = 1; return q + (int)sizeof(char[i += 3]); }
int main(void) { return f(1) != 10 || g(3) != 16 || h(1) != 5; }
