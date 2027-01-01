/* a global object with a drop of the name that a function of the type macro's text and the program's own give their locals */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
struct buf { own char *data; int n; };
static track<int> t;
static struct buf b[2];
static int f(void) { track<int> t = tracked<int>("inner", 2); track<int> u = move(t); return u.val; }
static int g(void) { struct buf b = { strdup("local"), 5 }; struct buf c = b; puts(c.data); free(c.data); return c.n; }
int main(void) { t = tracked<int>("global", 1); b[0].data = strdup("glob"); printf("%d %d %d %s\n", f(), g(), t.val, b[0].data); return 0; }
