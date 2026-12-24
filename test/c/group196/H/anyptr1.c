/* an any that holds a pointer, or a struct with one, is a borrow of its source */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <any.pl>
struct node { int v; }; typedef struct { const char *name; int k; } item;
int main(void) {
    int n = 1; int *p = &n; any<> a = p; printf("%d\n", *any_cast<int *>(a)); const char *k = "text"; any<> s = k; const char *t = any_cast<const char *>(s); puts(t);
    struct node x = { 7 }; struct node *q = &x; any<> b = q; printf("%d\n", any_cast<struct node *>(b)->v); item it = { "it", 3 }; any<> c = it; printf("%s\n", any_cast<item>(c).name);
    char *h = strdup("heap"); any<> d = h; printf("%s\n", any_cast<char *>(d)); reset(d); free(h); printf("%d\n", has_value(d)); any<> e = clone(a); printf("%d\n", *any_cast<int *>(e)); return 0;
}
