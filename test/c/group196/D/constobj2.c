/* ... beside C23 constexpr objects and enumerators (1.6.196) */
enum { EN = 300 }; constexpr int CE = 300; const int G = 300; const _Bool B1 = 1;
int f(unsigned char c, int a, int b) {
  constexpr int LC = 300;
  const int LK = 300;
  if (c == EN) return 1;
  if (c == CE) return 2;
  if (c == G) return 3;
  if (c == LC) return 4;
  if (c == LK) return 5;
  if ((a < b) == G) return 6;
  if ((a < b) == CE) return 7;
  if (c > LC + 1) return 8;
  c = CE; c = LC; c = G; c = LK;
  return 0;
}
