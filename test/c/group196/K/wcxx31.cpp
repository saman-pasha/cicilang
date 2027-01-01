#define FT __attribute__((fallthrough))
int f(int a, int n) {
  switch (a) {
  case 1: n++; FT;
  case 2: n++;
  case 3: break;
  case 4: { n++; } 
  case 5: ;
  case 6: while (1) n++;
  case 7: do { n++; } while (n);
  case 8: { n++; __attribute__((fallthrough)); }
  case 9: if (n) { return 1; } else { __attribute__((fallthrough)); }
  case 10: l: n++; goto l;
  case 11: switch (n) { case 1: return 1; default: return 2; }
  case 12: { case 13: n++; }
  default: ; }
  return n; }
