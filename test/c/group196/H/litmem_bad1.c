#include <stdio.h>
#include <stdlib.h>
struct sub { int id; const char *ctx; own struct sub *next; };
int main(void) { own struct sub *s = malloc(sizeof *s); if (!s) return 1; { char w[4] = "abc"; *s = (struct sub){1, w, NULL}; puts(s->ctx); } puts(s->ctx); free(s); return 0; }
