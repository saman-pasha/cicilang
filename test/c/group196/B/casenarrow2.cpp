int f(int n) {
  switch (n) {
  case 1L << 40: return 1;
  case 3000000000: return 2;
  case 7L: return 4;
  case 2147483648u: return 5;
  }
  return 0;
}
int g(unsigned char c) {
  switch (c) { case 300: return 1; case -1: return 2; case 255: return 3; }
  return 0;
}
int h(unsigned u) {
  switch (u) { case -1: return 1; case 'a': return 2; }
  return 0;
}
int l(long u) {
  switch (u) { case -1: return 1; case 18446744073709551615ul: return 2; }
  return 0;
}
int two(int n, long l) { switch (n) { case 1: switch (l) { case 1L << 40: return 1; } break; case 1L << 40: return 2; } return 0; }
