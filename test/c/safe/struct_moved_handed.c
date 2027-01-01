/* a struct handed by its address after its own field moved to a copy: the callee would read what the copy holds (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct person { own char *name; int age; } person;
static void show(const person *p) { printf("%s %d\n", p->name ? p->name : "-", p->age); }
int main(void) { person c = { strdup("ann"), 3 }; person d = c; show(&c); free(d.name); return 0; }
