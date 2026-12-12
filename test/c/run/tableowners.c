/* tableowners.c -- the own fields of the elements of a global array of records (1.6.128): each is an own slot of static
   storage, as a global's own pointer is (1.6.126) -- a store frees what the slot held, `free' and `move' take the
   pointer out and leave a null, and the value is a borrow that a store into any element ends. The check followed none
   of it: two stores lost the first block, and a plain copy of the field could be freed, the element left dangling. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static struct V table[2];
static void fill(int i, const char *t) { table[i].data = strdup(t); table[i].n = (int)strlen(t); }
static int total(void) { int n = 0; for (int i = 0; i < 2; i++) if (table[i].data) n += (int)strlen(table[i].data); return n; }
int main(void) {
    fill(0, "ab"); fill(1, "cde");
    fill(0, "z");                                       /* the store frees "ab" */
    for (int i = 0; i < 2; i++) printf("%s %d\n", table[i].data, table[i].n);
    const char *q = table[1].data;                      /* a borrow of the slot, read before any store */
    printf("%s %d\n", q, total());
    own char *o = move(table[1].data);                  /* the element out: the slot is null */
    printf("%s %d\n", o, total());
    free(o);
    free(table[0].data);                                /* and the slot is null again */
    printf("%d\n", total());
    return 0;
}
