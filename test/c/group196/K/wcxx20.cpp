enum E { E1, E2 };
int f(int a, enum E e, unsigned u, unsigned char c) {
  if (a < 0u) return 1;
 if (a >= 0u) return 2;
 if (0u > a) return 3;
 if (a > 0u) return 4;
 if (a == 0u) return 5;
 if (e == a) return 6;
 if (a < e) return 7;
 if (u < a) return 8;
 if (u + c == a) return 9;
 if ((u & 15) == a) return 10;
 if ((u & 15) < a) return 11;
 if (u % 8 == a) return 12;
 if ((u >> 4) == a) return 13;
 if ((u >> 4) < a) return 14;
  return 0; }
