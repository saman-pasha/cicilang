#include <stdio.h>
#include <string.h>
void ex(int); void ep(char *);
void w1(void) { printf("%g %d\n", nosuch(1), 2); }
void w2(void) { printf("%s\n", nosuch2()); }
void w3(void) { printf("%s %d\n", nosuch3(3), "a"); }
void w4(void) { printf("%d %s\n", nosuch4, 5); }
void w5(void) { printf("%p\n", nosuch5()); scanf("%d", nosuch6()); printf("%ld\n", 1 + nosuch7()); }
void w6(void) { ex(nosuch8()); ep(nosuch9()); char *c = nosuch10(); c = nosuch11() + 1; c = nosuch12(3); }
int w7(int a) { char *p; long l; if (a == nosuch13()) return "a"; p = strchr("a", nosuch14()); l = nosuch15() ? "a" : 0; return nosuch13() == p; }
void w8(void) { struct S *s = nosuch16(); int *i = nosuch16(); printf("%s", nosuch16()); double d = nosuch17(1.5, "a") / 0; nosuch18(1); nosuch18("a", 2); }
char *w9(void) { return nosuch19(); }
