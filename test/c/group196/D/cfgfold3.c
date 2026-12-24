int f(int i) { while (i | 1) { } }
int f2(int i) { for (;(i & 7) != 9;) i++; }
int f3(int i) { do i++; while (i | 1); }
int f4(int i) { while (i | 1) { if (i > 3) break; } }
int g(int i, int a, int b) {
  int r = 0;
  r += (i | 1) ? 1 : 1 << 40;
  r += ((i | 1) ? 1 : 1 << 40);
  r = a + ((i | 1) ? 1 : 1 << 40);
  r = b + (i | 1) ? 1 : 1 << 40;
  r = (i & 7) == 9 ? 1 << 40 : 1;
  r = ((i & 7) == 9) ? 1 << 40 : 1;
  char c = (i | 1) ? 1 : 300;
  char d = i | 1 ? 1 : 300;
  if ((i | 1) ? a : b) r++;
  return (i | 1) ? r : c + d + (1 << 40);
}
