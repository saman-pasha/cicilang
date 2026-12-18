// the same in C++, gettext an inline function with the mark (1.6.170)
#include <lk_intl.h>
extern "C" int printf(const char *, ...);
__attribute__((format_arg(2))) const char *tr(int k, const char *m);
const char *plain(const char *m);
int main(int argc, char **argv) {
  long l = argc;
  printf(gettext("%d\n"), l);
  printf(tr(1, "%d %d\n"), l);
  printf(plain("%d\n"), l);
  printf(gettext("%ld\n"), l);
  return 0;
}
