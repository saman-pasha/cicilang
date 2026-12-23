/* the labels' words (1.6.196): one never used, one twice, a goto to none, each at its line */
int one(int a) { int r = 0;
l0: r++;
l1: r += a; if (r < 9) goto l1;
l2: r += 2;
  { l3: r += 3; if (r < 20) goto l3; }
l4: return r; }
#if K == 1
int two(int a) { if (a) goto l1;
l0: a++;
l1: a += 2;
l0: return a; }
#elif K == 2
int two(int a) { if (a) goto l1; if (a > 4) goto l4;
l0: a++; if (a < 3) goto l0; if (a == 7) goto l9;
l1: return a; }
#endif
