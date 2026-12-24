/* enumerations that type names define, once in each scope, beside one that a declaration defines (1.6.208) */
int printf(const char *, ...);
enum Plain { P1 = 4, P2 };
int f(void) {
  int r = (enum E { C = 9 })3;
  { r += (int)sizeof(enum E { C = 20, D }) + C + D; }
  { r += (enum E { C = 9 })1 + C; }
  { r += (int)sizeof(enum G { H = 6 }) + H; }
  { r += (int)sizeof(enum G { H = 6 }) + H; enum G v = H; r += v; }
  { enum Loc { M = 2 }; r += (int)sizeof(enum { N = 3 }) + N + M; }
  return r + C + P2;
}
int g(int x) {
  if (x == (enum K { L = 2 })2) return L;
  if (x == (enum K { L = 2 })3) return L + P1;
  return P2;
}
int main(void) {
  printf("%d %d %d %d\n", f(), g(2), g(3), g(4));
  return 0;
}
