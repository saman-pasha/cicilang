constexpr long KK = 5000000000;
enum Big : long { bg = 1L << 40 };
int f(int n, unsigned u, long l, char c, short s, __int128 i) {
  switch (n) {
  case 4294967296: return 1;
  case -3000000000: return 2;
  case (3000000001): return 4;
  case 3000000002u: return 5;
  case 3000000000 + 3: return 5;
  case KK: return 5;
  case bg: return 6;
  case 0x7fffffffffffffff: return 7;
  case 18446744073709551615u: return 8;
  case +3000000009: return 8;
  }
  switch (u) {
  case 5000000000: return 1;
  case -1: return 2;
  case -5000000000: return 2;
  case -1L: return 2;
  }
  switch (l) {
  case 9223372036854775808u: return 1;
  case 18446744073709551615u: return 2;
  }
  switch (c) { case 5000000000: return 1; case 70000: return 1; }
  switch (s) { case 5000000000: return 1; case 70000: return 1; }
  switch (i) { case 5000000000: return 1; case 70000: return 1; }
  switch (n) { case (int)5000000000: return 1; case int(70000): return 1; }
  switch (n) { case sizeof(int): return 1; case 5000000000L - 4999999999L: return 1; case true: return 7; }
  switch (u) { case sizeof(int): return 1; case 'a' - 'b': return 1; case ~0u: return 6; case ~0: return 7; }
  return 0;
}
