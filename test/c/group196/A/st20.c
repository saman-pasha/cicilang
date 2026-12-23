/* A header that <...> finds in a directory of -isystem is the text of the file, as clang reads it, its warnings unsaid (1.6.198,
   ccl_angle_own/2): the macros of the headers before it, the includer's typedefs and macros */
#include <stdio.h>
#include <l1.h>
#include <l2.h>
#include <l3.h>
typedef short word_t;
#define WIDTH 3
#define MINE 4
#include <ls.h>
int main(void) { printf("%d %d %d %d\n", VAL, l3, lsum(), (int)sizeof(lsa)); return 0; }
