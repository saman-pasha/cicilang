/* C23's written types, and the values past the largest integer in C */
int n;
enum F : int { c1 = 1ll << 40, c2 };
enum G : unsigned char { g1 = 300, g2 = -1, g3 = 255,
  g4 };
enum J : bool { j1 = 2 };
enum K : long { k1 = 9223372036854775807, k2 };
enum U { u1 = 18446744073709551615ull, u2 };
enum W { w1 = 9223372036854775807, w2 };
enum X { x1 = 2147483647, x2 };
enum Y { y1 = 1ull << 63, y2 = -1 };
