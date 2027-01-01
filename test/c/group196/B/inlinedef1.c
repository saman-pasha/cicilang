/* C99's inline definition in the file is no external definition (1.6.214; C17 6.7.4/7): inlinedef2.c has f1 */
#include <stdio.h>
#include "inlinedef1.h"
inline int f1(int x) { return x + 1; }
inline int f2(int x) { return x + 2; }
extern inline int f3(int);
inline int isalpha(int c) { return c; }
inline __attribute__((gnu_inline)) int f4(int x) { return x + 4; }
int main(void) { printf("%d %d %d %d\n", f1(1), f2(1), f3(1), f4(1)); return 0; }
