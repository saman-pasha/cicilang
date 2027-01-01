/* no statement before a switch's first label is reached, and a nested default takes every other value */
#include <stdio.h>
#include <stdlib.h>
int k(int x) { char *p = malloc(3); switch (x) { { free(p); case 1: free(p); break; } default: free(p); } return x; }
int m(int x) { char *p = malloc(3); switch (x) { case 1: free(p); break; { default: free(p); } } return x; }
int main(void) { printf("%d %d %d %d\n", k(1), k(2), m(1), m(2)); return 0; }
