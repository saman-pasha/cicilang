/* AFTER AN ERROR OF THE UNIT, THE WORDS THAT CLANG HOLDS TO A BODY'S END ARE ALL SAID AND A LATER BODY'S CFG IS NOT WALKED,
   for the driver gate (1.6.173): a library function of no declaration, labs with no <stdlib.h>, is an error that the build goes on from; the words in code
   that no path reaches, of the function that holds it, before it and after it, and of a later function, are said; the end
   of no value of a function before the error is clang's word, and of one after it is not */
#include <string.h>
int before(int a) { if (a) return 1; }
int main(int argc, char **argv) {
  char b4[4], b8[8] = "abcdefg";
  int a[3], z = 0;
  if (0) a[5] = 1;
  z = labs(argc);
  if (0) memcpy(b4, b8, 8);
  if (0) z = 1 / 0;
  if (argc > 100) { return 1; a[7] = 2; }
  return b4[0] + z;
}
int after(int a) { if (a) return 1; }
int later(int a) { int b[2]; if (0) b[4] = 1; return a; }
