/* a record whose list is empty and whose plain member is dead */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
struct dir { own struct sub *subs; const char *name; };
static void name(struct dir *d, const char *u) { d->name = u; }
static void say(const struct dir *d) { puts(d->name); }
int main(void) { struct dir d = {0}; { char w[4] = "abc"; name(&d, w); say(&d); } say(&d); return 0; }
