/* structhanded.c -- a struct with an own field handed by its address (1.6.128): before the field moves to a copy, by the
   copy after it, and after a free once the field holds a null. The struct's address while a field of it is moved or
   freed is refused (test/c/safe/struct_moved_handed.c, struct_freed_handed.c). C alone: in C++ the call may throw
   while the owner is live, the rule of 0.237. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct person { own char *name; int age; } person;
static void show(const person *p) { printf("%s %d\n", p->name ? p->name : "-", p->age); }
int main(void) {
    person c = { strdup("ann"), 3 };
    show(&c);
    person d = c;
    show(&d);
    free(d.name); d.name = NULL;
    show(&d);
    return 0;
}
