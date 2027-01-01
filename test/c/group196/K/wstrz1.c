#include <stddef.h>
char a[3] = "abc"; char b[4] = "abc"; struct S { char n[2]; int k; } s = { "xy", 1 }, t[] = { { "ab", 1 },
  { "c",
   2 }, { "de", 3 } };
wchar_t w[2] = L"ab"; char c[] = "abc"; unsigned char d[3] = {"abc"};
char ns[3] __attribute__((nonstring)) = "abc";
char m[2][2] = {"ab",
 "c", };
int f(void) { char z[2] = "hi"; static char y[1] = "h"; return z[0] + y[0]; }
