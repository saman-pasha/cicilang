/* a loop with a continue, and one with a break in a switch, over an array of pointers */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int argc, char **argv) { (void)argv; int x = 1, y = 2, s = 0; int *v[2] = { &x, &y }; for (int i = 0; i < 2; i++) { if (i == argc) continue; s += *v[i]; } for (int i = 0; i < 2; i++) { if (*v[i] == 2) break; s += *v[i]; } for (int k = 0; k < 3; k++) { for (int i = 0; i < 2; i++) { if (i == 1) break; s += *v[i]; } s += 10; } printf("%d\n", s); return 0; }
