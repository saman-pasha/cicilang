#include <stdio.h>
int main(void) { static const char *const p = &"abc"[1]; static const char *q; q = &"xyz"[2]; printf("%s %s\n", p, q); return 0; }
