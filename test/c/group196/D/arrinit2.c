// an array made of a compound literal, GNU's (1.6.196)
#include <stdio.h>
int d7[] = (int[]){ 1, 2 };
int d8[4] = (int[4]){ 1, 2 };
const char *names[] = (const char *[]){ "a", "bc" };
int main(void) {
  int n = 7; int a[] = (int[]){ n, n + 1, 3 }; char s[] = (char[]){ 'a', 'b', 0 }; int b[5] = (int[5]){ [2] = n };
  printf("%zu %d %d %d %zu %s %zu %s\n", sizeof d7, d7[1], d8[1], d8[3], sizeof a, s, sizeof names / sizeof *names, names[1]);
  printf("%d %d %d\n", a[1], b[2], b[4]); return 0; }
