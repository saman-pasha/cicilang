#include <stdio.h>
const char s[] = "ÿþAé"; int c = 'é'; int m = 'aé';
int main(void) { printf("%zu %d %d %d %d %d\n", sizeof s, s[0], s[1], s[3], c, m); return 0; }
