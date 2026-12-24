#include <stdio.h>
#include <stdint.h>
#include <uchar.h>
typedef unsigned char byte; typedef signed char i8; typedef __CHAR16_TYPE__ c16; typedef char ch; typedef const ch cch;
uint8_t k[] = {"abc"}; byte b[] = {"de"}; i8 s[] = {"fghi"}; ch c[] = {"jk"}; cch d[] = {"lmn"}; c16 w[] = {u"op"}; char16_t w2[] = {u"qrs"}; const char *ps[] = {"x"}; uint8_t two[][4] = {{"abc"}, {"def"}};
struct S { uint8_t t[8]; ch u[4]; } st = { {"hello"}, {"abc"} };
int main(void) {
  uint8_t lk[] = {"local"}; c16 lw[] = {u"wide"}; byte *p = (uint8_t[]){"lit"};
  printf("%zu %zu %zu %zu %zu %zu %zu %zu %zu\n", sizeof k, sizeof b, sizeof s, sizeof c, sizeof d, sizeof w, sizeof w2, sizeof ps, sizeof two);
  printf("%s %s %s %s %s %d %d %s %s\n", k, b, s, c, d, w[1], w2[2], ps[0], two[1]);
  printf("%zu %zu %s %d %s %s %s\n", sizeof lk, sizeof lw, lk, lw[3], p, st.t, st.u);
  return 0;
}
