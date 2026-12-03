/* iconv_leak.c -- iconv_open's handle, tested against (iconv_t)-1, never closed (1.6.97): refused at the return */
#include <iconv.h>
int main(void) {
  iconv_t cd = iconv_open("UTF-8", "ISO-8859-1");
  if (cd == (iconv_t)-1) return 1;
  return 0;
}
