/* GCC's __sync_fetch_and_nand and __sync_nand_and_fetch (1.6.88), ~(*p & v), and the __atomic builtins of nand, beside clang's
   outputs */
int printf(const char *, ...);
int main(void) {
  int x = 12;
  int a = __sync_fetch_and_nand(&x, 10);
  printf("%d %d\n", a, x);
  int b = __sync_nand_and_fetch(&x, 7);
  printf("%d %d\n", b, x);
  unsigned char c = 0xF0;
  unsigned char d = __sync_nand_and_fetch(&c, 0x3C);
  printf("%u %u\n", d, c);
  long y = 5;
  long e = __atomic_fetch_nand(&y, 3L, 5);
  long f = __atomic_nand_fetch(&y, 1L, 0);
  printf("%ld %ld %ld\n", e, f, y);
  return 0;
}
