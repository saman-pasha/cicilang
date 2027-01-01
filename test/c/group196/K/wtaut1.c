_Bool ba(void); _Bool bb(void);
int f1(int a, int b, unsigned u) {
  if (b == b) a++;
  if (ba() & bb()) a++;
  if (ba() | bb()) a++;
  if (a << 1) a++;
  if (a > 5 && a < 3) b++;
  if (a < 5 || a > 3) b++;
  if (a != 1 || a != 2) b++;
  if (a == 1 && a == 2) b++;
  if (1 == a && a == 2) { if (b > 3 && b < 3) a++; }
  if (a > 3 && b < 3) b++;
  if (a > 3 && a < 5) b++;
  if (u > 3u && u < 2u) b++;
  if ((a & 4) == 3) b++;
  if ((a | 4) != 3) b++;
  if ((a & 7) == 3) b++;
  if (a | 1) b++;
  while (a > 5 && a < 3) b++;
  b = a > 5 && a < 3;
  int z = a > b; for (int i = 0; i > 5 && i < 3; i++) z++;
  return b + z; }
