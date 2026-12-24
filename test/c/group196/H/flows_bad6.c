/* a member stored from another of the same object */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct L { const char *cur, *tok; }; static void next(struct L *l) { l->tok = l->cur; l->cur++; }
int main(void) { struct L l; { char b[4] = "abc"; l.cur = b; l.tok = 0; next(&l); l.cur = 0; } printf("%s\n", l.tok); return 0; }
