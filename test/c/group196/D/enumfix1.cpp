// an enumerator that the written type of its enumeration does not hold
enum F : int { c1 = 1ll << 40, c2 };
enum G : unsigned char { g1 = 300,
  g2 = -1,
  g3 };
enum H : unsigned char { h1 = 255, h2, h3 };
enum class I : signed char { i1 = 127,
  i2, i3 = 128u };
enum J : bool { j1 = 2,
  j2 = 1, j3 };
enum class K { k1 = 2147483648,
  k2 = -2147483649ll, k3 = 2147483647,
  k4 };
enum L : unsigned { l1 = -1,
  l2 = 4294967295u, l3 };
enum M : long { v1 = 9223372036854775807, v2 };
enum N : unsigned long { n1 = 18446744073709551615ull, n2 };
enum O : bool { o1 = 4, o2 };
