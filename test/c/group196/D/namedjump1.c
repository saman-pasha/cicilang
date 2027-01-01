int f(int n) {
  while (n) { break x; }
x: while (n) { for (;;) { if (n == 3) break x; if (n == 2) continue x; break; } n--; }
y: n++;
  while (n) { continue y; }
z: switch (n) { case 1: while (n--) { if (n == 7) break z; if (n == 6) continue z; } }
  { x2: { while (n) { break x2; } } }
  break x;
  continue w 3;
  return n;
}
