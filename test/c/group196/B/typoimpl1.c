// the names that undeclared calls declare, and one misspelled name in several blocks (1.6.214)
#include <stdio.h>
int f(int a) { alloc_one(1);
 alloc_onex(1);
 { if (a) { alloc_oney(2); } }
 return 0; }
int g(char *b) { printff("a");
 printfff("b");
 { putss(b); fputss(b, stdout); }
 puttss(b);
 return 0; }
int h(char *b) { if (b) { printff("a"); } else { printff("b"); }
 return 0; }
int i(char *b) { { fprintff(stdout, "a"); }
 { fprintff(stdout, "b"); } fprintff(stdout, "c"); return 0; }
