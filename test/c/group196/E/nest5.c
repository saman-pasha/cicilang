int printf(const char *, ...);
enum { K = 2 };
int main(void) { int n = 0;
  switch (K) { case 1: n = 1; break; if (n) { case 2: n = 22; } }
  printf("%d\n", n);
  switch (3) { do { n++; case 3: n += 100; } while (n < 50); }
  printf("%d\n", n);
  switch (sizeof(int)) { lab: { default: n = 7; } }
  printf("%d\n", n); return 0; }
