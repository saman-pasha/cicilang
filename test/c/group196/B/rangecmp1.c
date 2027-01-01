int f11(int n) { return n > 2147483647 || n >= -2147483648 || n > 2147483648; }
int f12(unsigned char c) { return c == 256 || c < 0 || c > 255 || c != -1; }
int f13(_Bool b) { return b == 2; }
int f14(_Bool b) { return b > 1; }
int f15(_Bool b) { return b < 0; }
int f16(int n) { return n > 2147483648; }
int f17(int a) { return (a > 1) < 0; }
int main(void) { return 0; }
