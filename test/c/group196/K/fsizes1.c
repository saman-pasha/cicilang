#include <stdio.h>
#include <wchar.h>
#include <limits.h>
enum E { A, B }; enum N { M = -1, P = 200 }; enum W { BIG = 70000 }; struct P { char c; int i; }; struct Q { char c; double d; enum E e; }; typedef enum { X1, X2 } T;
#pragma pack(4)
struct R { char c; double d; };
#pragma pack()
struct S { char c; double d; };
enum E g = B; T gt = X2; wchar_t gw[] = L"h\u00e9\U0001F600"; const wchar_t *gp = L"abc";
int cmp(char a, unsigned char b) { return a == b; }
int more(int x) { return x + 1 > x; }
int sum(enum E e, enum N n) { return e + n; }
int main(void) {
  char c = (char)200; signed char sc = (signed char)200; char s[] = "\xff\x80"; volatile int m = INT_MAX;
  printf("%d %d %d %d %d\n", c, sc, s[0], CHAR_MIN, CHAR_MAX);
  printf("%d %d %d %d\n", (int)sizeof(enum E), (int)sizeof(enum N), (int)sizeof(enum W), (int)sizeof(T));
  printf("%d %d %d %d %d\n", (int)sizeof(struct P), (int)sizeof(struct Q), (int)sizeof(struct R), (int)sizeof(struct S), (int)_Alignof(struct P));
  printf("%d %d %d %d\n", (int)sizeof(wchar_t), (int)sizeof gw, (int)sizeof(L"ab"), (int)sizeof(L'a'));
  for (int i = 0; i < (int)(sizeof gw / sizeof *gw); i++) printf("%x ", (unsigned)gw[i]); printf("%d\n", gp[1]);
  printf("%d %d %d %d\n", c > 0, 'a' + '\xf0', cmp(c, 200), '\xf0' < 0);
  printf("%d %d\n", more(m), sum(g, P)); g++; printf("%d %d\n", g, gt);
  wchar_t v = L'\xffff'; printf("%d %d\n", v < 0, (wchar_t)-1 < 0);
  short sh = 32767; sh++; printf("%d\n", sh); sh = -32768; --sh; printf("%d\n", sh); signed char k = 127; k++; printf("%d %d\n", k, k > 0);
  struct { unsigned a : 3; enum E e : 2; char c : 4; } b = { 5, B, 9 }; printf("%d %d %d %d\n", b.a, b.e, b.c, (int)sizeof b);
  switch (g) { case A: printf("A\n"); break; case B: printf("B\n"); break; default: printf("%d\n", (int)g); }
  return 0; }
