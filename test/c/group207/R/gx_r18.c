int printf(const char *, ...);
int f(unsigned long l) { switch (l) { case 0 ... 9: return 1; case 0x7fffffffffffffff ... ~0UL: return 2; case 0x1000000000000000 ... 0x1000000000000003: return 3; case 0x2000000000000000: return 4; case 1000 ... 0x0fffffffffffffff: return 5; } return 0; }
int g(long l) { switch (l) { case -0x7fffffffffffffff - 1 ... -0x1000000000000001: return 1; case -0x1000000000000000 ... -5: return 2; case -4 ... 0x1000000000000000: return 3; case 0x7ffffffffffffffe ... 0x7fffffffffffffff: return 4; default: return 0; } }
int h(unsigned char c) { switch (c) { case 0 ... 255: return 1; } return 0; }
int main(void) { unsigned long a[] = {0, 9, 10, 999, 1000, 0x0fffffffffffffff, 0x1000000000000000, 0x1000000000000003, 0x1000000000000004, 0x2000000000000000, 0x7ffffffffffffffe, 0x7fffffffffffffff, ~0UL}; for (int i = 0; i < 13; i++) printf("%d ", f(a[i]));
  long b[] = {-0x7fffffffffffffff - 1, -0x1000000000000001, -0x1000000000000000, -5, -4, 0, 0x1000000000000000, 0x1000000000000001, 0x7ffffffffffffffd, 0x7ffffffffffffffe, 0x7fffffffffffffff}; for (int i = 0; i < 11; i++) printf("%d ", g(b[i])); printf("%d\n", h(200)); return 0; }
