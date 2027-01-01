/* a struct handed by its address after its own field was freed: the callee would read a freed block (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct person { own char *name; int age; } person;
static void show(const person *p) { printf("%s %d\n", p->name ? p->name : "-", p->age); }
int main(void) { person c = { strdup("ann"), 3 }; free(c.name); show(&c); return 0; }
