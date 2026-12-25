/* a record copied whole into a static slot is the slot's */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
static struct job g[2];
static void f(struct job t) { g[0] = t; free(t.name); }
int main(void) { f((struct job){1, strdup("a")}); g[0].name = strdup("b"); return 0; }
