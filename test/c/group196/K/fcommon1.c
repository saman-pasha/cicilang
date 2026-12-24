#include <stdio.h>
int shared, table[4]; double half; static int mine; void bump(void); int start = 3;
int main(void) { shared = 5; bump(); printf("%d %d %g %d %d\n", shared, table[2], half, mine, start); return 0; }
