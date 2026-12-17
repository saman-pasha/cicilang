/* LIBRARY HEADERS WHOSE RAW READ IS NOT THEIR TEXT (1.6.166), by an extra library directory (COCOLOG_LIBRARY): an item in a
   conditional's arm, an #include in each arm, a predefined macro as a type, a macro of an included header in a declaration, a
   header of no guard -- each form of Apple's SDK that the Mac job met --, a macro of the header's own and of a
   preprocessed header inside it, a header that its includer alone may read, a first conditional that is no guard, and a header
   whose raw read is its text; the lines are clang's */
#include <stdio.h>
#include <lk_types/lk_intmax.h>
#include <lk_machine.h>
#include <lk_plain.h>
#include <lk_tab.h>
#include <lk_once.h>
#include <lk_own.h>
#include <lk_guard.h>
#include <lk_outer.h>
#include <lk_use.h>
#include <lk_half.h>
#define TN(x) _Generic((x), int: "int", long: "long", unsigned long: "unsigned long", unsigned short: "unsigned short", double: "double", default: "other")
int lk_absent_fn(int a, int b) { return a + b; }
typedef int lk_absent_t;
int main(void) {
  lk_intmax_t im = 12; lk_arch_t a = 1; lk_name_t nm; lk_size_t z = 2; lk_ptrdiff_t d = 3; struct lk_tab t; lk_tag_t g = 4; lk_once_t o = 5; lk_absent_t ab = 6;
  printf("%s %zu %s %zu %s %s %s %zu %zu %s %s %s %d %d\n", TN(im), sizeof im, TN(a), sizeof nm, LK_ARCH, TN(z), TN(d), sizeof t.cells / sizeof t.cells[0], sizeof t, TN(t.tag), TN(g), TN(o),
         lk_absent_fn(1, 2), ab);
  struct lk_own w; lk_plain_int_t pi = 7; lk_guard_size_t gs = 8; lk_inner_t in = 9;
  struct lk_use us; lk_half_t hf = 2;
  printf("%zu %s %s %zu %d %zu %s\n", sizeof w, TN(pi), TN(gs), sizeof in, lk_inner_pick(1), sizeof us, TN(hf));
  return (int)(im + a + z + d + g + o) - 27 + (int)(pi + gs + in + hf) - 26;
}
