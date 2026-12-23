int f(char c, short s, int n) { c <<= 9; s >>= 20; n <<= 33; c = c << 9; return c + s + n; }
int main(void) { return 0; }
