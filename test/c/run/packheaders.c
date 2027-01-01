/* #PRAGMA PACK'S CAP ACROSS THE PROGRAM'S OWN HEADERS (1.6.104): the cap at an #include is the header's, and the cap at the
   header's own #include of another header is that header's; each file's read had begun with no cap, and the structs of a
   header included under `#pragma pack(push, 2)' had their natural layout -- 8 bytes for `struct { char c; int i; }', where
   clang lays 6. A header included a second time, guarded, keeps the layout of its first #include */
#include <stdio.h>
#include <stddef.h>
#pragma pack(push, 2)
#include "packheaders1.h"
#pragma pack(pop)
#include "packheaders3.h"
#include "packheaders4.h"
struct ph_main { char c; int i; };
int main(void) {
  struct ph_one o = {1, 2};
  struct ph_four f = {3, 4.5};
  printf("%zu %zu %zu %zu %zu\n", sizeof(struct ph_one), sizeof(struct ph_two), sizeof(struct ph_three), sizeof(struct ph_four), sizeof(struct ph_main));
  printf("%zu %zu %zu %zu\n", offsetof(struct ph_one, i), offsetof(struct ph_two, l), offsetof(struct ph_three, i), offsetof(struct ph_four, d));
  printf("%d %d %d %.1f\n", o.c, o.i, f.c, f.d);
  return 0;
}
