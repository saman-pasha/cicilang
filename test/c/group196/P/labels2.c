/* a goto to a label that the function does not have, among many that it has (1.6.196) */
int one(int a) { int r = 0;
l0: r++; if (r > 90) goto l4;
l1: r += a; if (r < 9) goto l1;
l2: r += 2; if (r < 9) goto l0;
  { l3: r += 3; if (r < 20) goto l3; else if (r < 21) goto l2; }
l4: return r; }
int two(int a) { if (a) goto l1; if (a > 4) goto l4;
l0: a++; if (a < 3) goto l0; if (a == 7) goto l9;
l4: a--;
l1: return a; }
