int f(int n) {
a: b: while (n) { if (n == 2) break a; if (n == 3) continue b; n--; }
c: ;
d: { while (n) { break c; } }
  return n;
}
