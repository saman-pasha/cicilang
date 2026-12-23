/* the words of one line in the line's order: an error's name before a specifier written twice, and an unknown attribute's */
void cl(int *); extern int g;
int f1(void) { int x __attribute__((cleanup(3))) = 1; const const int a2 = 1; return x + a2; }
int f2(void) { const const int a2 = 1; int x __attribute__((cleanup(3))) = 1; return x + a2; }
int m1 __attribute__((mode(NOPE))); const const int b1;
const const int b2; int m2 __attribute__((mode(NOPE)));
__attribute__((constructor("a"))) void g1(void) {} const const int b3; __attribute__((nosuch)) int b4;
int f3(void) { const const int a2 = 1; return undecl1 + a2; }
int f4(void) { int k = undecl2; const const int a2 = 1; return k + a2; }
int f5(void) { int k = undecl3; return k; } __attribute__((nosuch2)) int b5;
__attribute__((nosuch3)) int b6; int f6(void) { return undecl4; }
int f7(void) { return undecl5; } __attribute__((nosuch4)) int b7;
__attribute__((mode(NOPE))) const const int m9; int k9 = 1;
__attribute__((nosuch5)) int b8; const const int b9; __attribute__((nosuch6)) int b10; const const int b11;
__attribute__((nosuch25)) const const int b28; const const int b29; __attribute__((cold)) const const int b210;
__attribute__((cold)) int c21; const const int b211;
const const int b212, *b213; __attribute__((nosuch26)) int b214;
int f20(void) { const const int a = 1; return a; } __attribute__((nosuch27)) int b215; int g20(void) { __attribute__((nosuch28)) int a = 1; const const int b2 = 2; return a + b2; }
