// 1.6.214: a function and an object that weak_import marks and nothing defines are null
#include <stdio.h>
extern int nofn(int) __attribute__((weak_import)); extern int noobj __attribute__((__weak_import__)); int has(int) __attribute__((weak_import)); int has(int x) { return x + 1; }
int main(void) { printf("%d %d %d\n", nofn ? nofn(1) : -1, &noobj ? noobj : -2, has(3)); return 0; }
