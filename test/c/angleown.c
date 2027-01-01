/* AN OWN HEADER THAT <...> FINDS THROUGH -I (1.6.182): read as the program's, as clang reads it -- the macros of the file
   before it, its #warning and a macro of it defined again after it --; it was read as the library's, with no macro of the
   file, `0 7', and no word */
#include <stdio.h>
#define AO_WANT 3
#include <aocfg.h>
#define AO_TWICE 2
int main(void) { printf("%d %d\n", ao_wanted, AO_FROM); return 0; }
