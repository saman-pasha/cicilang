/* a literal widened to 128 bits, in a file's initializer and in a function (1.6.214) */
int printf(const char *, ...);
unsigned __int128 g = ((unsigned __int128)0xF0F0F0F0FULL << 64) | 0x0123456789ABCDEFULL;
__int128 h = -1L;
int main(void) {
  unsigned __int128 x = g + 5L;
  x |= 0x7000000000000000L;
  printf("%llx %llx %lld\n", (unsigned long long)(x >> 64), (unsigned long long)x, (long long)h);
  return 0;
}
