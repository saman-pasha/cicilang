/* a format through a function that GCC's format_arg marks (1.6.170): gettext as a macro of libintl_gettext, GNU's header on a Mac,
   dgettext, and the program's own; a function with no mark gives no format */
#include <lk_intl.h>
int printf(const char *, ...);
__attribute__((format_arg(2))) const char *tr(int k, const char *m);
const char *plain(const char *m);
int main(int argc, char **argv) {
  long l = argc;
  printf(gettext("%d\n"), l);
  printf(dgettext("dom", "%s\n"), l);
  printf(tr(1, "%d %d\n"), l);
  printf(plain("%d\n"), l);
  printf(gettext("%ld\n"), l);
  return 0;
}
