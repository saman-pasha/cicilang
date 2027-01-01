/* cicilang 1.6.214: the items that a later one overrides are none of the list's conversions, a designated element's item is */
struct P { char a; int b; };
struct P v1 = {.b = 1.5, .a = 300, .b = 2.5};
struct P v2 = {1, 2, .b = 3.5};
int ar[] = {[1] = 1.5, 2, [1] = 3.5};
struct P *v3 = &(struct P){.b = 1.5, .a = 300, .b = 2.5};
void f(void) { struct P v4 = {.b = 1.5, .a = 300, .b = 2.5}; struct P *v5 = &(struct P){.b = 1.5, .a = 300, .b = 2.5}; (void)v4; (void)v5; }
