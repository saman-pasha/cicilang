/* The bit counts over their parameter's type (1.6.89): clz, ctz and popcount bring the operand to unsigned int, unsigned
   long or unsigned long long first, as clang does, at run time and in a constant; the g forms count over the operand's own
   type; ffs, parity and clrsb fold in a constant too. */
#include <stdio.h>
int a1[__builtin_popcount(0xFFFFFFFFFFLL)];
int a2[__builtin_clz((unsigned char)1)];
int a3[__builtin_ffs(8)];
int a4[__builtin_parity(7u) + 1];
int a5[__builtin_clrsb(1)];
int a6[__builtin_ctzg(0u, 5)];
int a7[__builtin_clrsbll(-1LL)];
int a8[__builtin_ffsll(1LL << 50)];
int a9[__builtin_popcountl(-1L)];
int main(int argc, char **argv) {
  long long big = 0xFFFFFFFFFFLL + argc - 3;
  unsigned char c = (unsigned char)(argc - 2);
  short s = (short)(argc - 1);
  unsigned long ul = 1UL << 40;
  double d = 6.75 + argc - 3;
  printf("%d %d %d %d\n", __builtin_popcount(big), __builtin_clz(c), __builtin_ctz(s), __builtin_popcountl(big));
  printf("%d %d %d %d\n", __builtin_clzll(c), __builtin_ctzl(ul), __builtin_popcount(-1), __builtin_popcount(d));
  printf("%d %d %d\n", __builtin_clzg(c), __builtin_popcountg((unsigned short)0xFFFF), __builtin_ctzg((unsigned char)0, argc));
  printf("%d %d %d %d %d\n", (int)(sizeof a1 / sizeof a1[0]), (int)(sizeof a2 / 4), (int)(sizeof a3 / 4), (int)(sizeof a4 / 4), (int)(sizeof a5 / 4));
  printf("%d %d %d %d\n", (int)(sizeof a6 / 4), (int)(sizeof a7 / 4), (int)(sizeof a8 / 4), (int)(sizeof a9 / 4));
  return 0;
}
