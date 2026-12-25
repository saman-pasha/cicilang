int g(int a, int b, unsigned u, float f, double d, long l) {
  if (a < b &&
      b < u) return 1;
  if (a
      < u ||
      b ==
      u) return 2;
  while (a < 1 && 5
      + u > b) a++;
  int k = (int)f + b
     + l;
  short s = a
     * 2;
  for (int i = 0;
     i < u;
     i++) k += i;
  return a <
     u ? b : k + s;
}
