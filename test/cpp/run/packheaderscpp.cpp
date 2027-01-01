// #PRAGMA PACK'S CAP ACROSS THE PROGRAM'S OWN HEADERS IN C++ (1.6.104): the C fixture's headers, read by a C++ unit -- the cap
// at an #include is the header's and its own included header's, and a header's own cap around its #include stays its own
#include <cstdio>
#include <cstddef>
#pragma pack(push, 2)
#include "../../c/run/packheaders1.h"
#pragma pack(pop)
#include "../../c/run/packheaders3.h"
struct ph_main { char c; int i; };
int main() {
  ph_one o{1, 2};
  std::printf("%zu %zu %zu %zu %zu\n", sizeof(ph_one), sizeof(ph_two), sizeof(ph_three), sizeof(ph_four), sizeof(ph_main));
  std::printf("%zu %zu %d %d\n", offsetof(ph_one, i), offsetof(ph_four, d), o.c, o.i);
  return 0;
}
