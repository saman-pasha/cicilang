#include <stdio.h>
#define TWO(a, b) a, b
#define ST(x) #x
int arr[] = { __LINE__, \
  __LINE__,  \
  TWO(__LINE__, \
      __LINE__) }, brr[] = { 1 + \
__LINE__ };
int f(int n) {
  signed char c; \
  c = 300; \
  if (n) \
    c = 301;
  retu\
rn c; }
const char *s = "a\
b" "c" \
  ST(a \
     b);
// comment \
int hidden = 'ab';
int k = /* x \
  */ 'cd';
int main(void) {
  int kk = 2, w = 1 + +\
+kk, v = w \
>\
> 1, u = L\
'x' + 0x\
1f; /\
/ gone int w = 3;
  int t = u /* one *\
/ + 1;
  for (int i = 0; i < 4; i++) printf("%d ", arr[i] + brr[0]);
  printf("%d %s %d %d %d %d %d\n", f(1), s, k, w, v, u, t);
  return 0;
}
