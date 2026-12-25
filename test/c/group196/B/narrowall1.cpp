// each narrowing of a declaration's braced list, and the conversions after them (1.6.214)
void n(int k) {
  char c[] = { k, 300 };
  char d = { 300 };
  signed char e[2] = { 400, k };
  signed char f = { k };
  struct P { char a; float b; } p = { k, 16777217 }, q = { 300, 1.5 };
  unsigned char g[3] = { 1.5, -1, k };
}
char gc[] = { 300, 400 };
struct R { char a[2]; int b; } r = { { 300, 301 }, 2.5 };
struct W { int a; char c; }; W w[] = { { 1, 300 },
   { 2, 2.5 } }; int gi; char one = { gi };
void v(int k) { W w[2] = { { k, 400 }, { 1.5, 1 } }; int m[2][2] = { { 1, 2.5 }, { 3.5, 4 } }; int fl[2][2] = { 1, 2.5, 3.5, 4 }; char ok[] = { 'a', 1 }; }
