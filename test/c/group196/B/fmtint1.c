#include <ctype.h>
#include <stdio.h>
void a6(void) { int x; x == 2; isdigit(2); }
void a7(void) { int x; isdigit(3); isdigit(x); x; }
void a8(int x) { x; }
void a9(int x) { x; isdigit(x); }
void c4(char *b) { printf(b); nope; }
void c5(char *b) { printf(b); printf(3); }
void c6(char *b) { printf(b); fprintf(3, "a"); }
void c7(char *b) { printf(b); fprintf("%d\n", 3); }
void c8(char *b) { printf(b); fprintf(stderr, 3); }
void c9(char *b) { printf(b); printf(); }
void b1(char *b) { fprintf(stderr, b); fprintf("a", 3);
  printf(b); fprintf("a", 3);
  printf(b);
  fprintf("a", 3); }
