#include <stdlib.h>
struct ent { int k; struct ent *next; }; struct ent *gh;
struct ent *pop(void) { struct ent *n = gh; if (n) gh = n->next; return n; }
int main(void) { struct ent *e = pop(); free(e); return 0; }
