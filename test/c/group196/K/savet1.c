/* -save-temps=obj with -dD: the build's steps beside its output, the #define lines among the preprocessed text's (1.6.214) */
#include <stdio.h>
#include <string.h>
#include "savet1.h"
#define SV_A 1
#define  SV_F( a,b )   a  +  b   /* c */
#define SV_G(x, ...) f(x, __VA_ARGS__) "s  t"
#undef SV_A
#define SV_H(x, y...) f(x, ## y) #x
static char *dir(char *s) { char *p = strrchr(s, '/'); if (p) p[1] = 0; return s; }
int main(int argc, char **argv) {
  char d[4096], p[4200], l[4096]; const char *x[] = { "i", "s", "o" };
  snprintf(d, sizeof d, "%s", argv[0]); dir(d);
  for (int i = 0; i < 3; i++) {
    snprintf(p, sizeof p, "%ssavet1.%s", d, x[i]);
    FILE *f = fopen(p, "r"); printf("%s %d\n", x[i], f != 0);
    if (!f) continue;
    if (i == 0) while (fgets(l, sizeof l, f)) if (l[0] == '#' && (strstr(l, "SV_") || strstr(l, "SVH") || strstr(l, "define __GNUC__"))) fputs(l, stdout);
    fclose(f); remove(p); }
  snprintf(p, sizeof p, "%ssavet1.ll", d); remove(p); snprintf(p, sizeof p, "%ssavet1.bc", d); remove(p);
  return SV_F(1, 2) + SVH; }
