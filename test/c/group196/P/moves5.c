/* a record of owners moved: what is left behind is empty, and what was moved is whole */
#include <stdio.h>
#include <stdlib.h>
struct W { own char *name; int id; long pad[5]; };
static struct W make(int i) { struct W w = { 0 }; w.name = malloc(16); if (w.name) snprintf(w.name, 16, "w%d", i); w.id = i; w.pad[4] = i; return w; }
static void done(struct W *w) { free(w->name); w->name = 0; }
static long show(const struct W *w) { return printf("%s %d %ld\n", w->name ? w->name : "-", w->id, w->pad[4]); }
int main(void) {
    struct W a = make(1), b = make(2);
    show(&a);
    free(a.name); a.name = 0; a = move(b); show(&a);
    struct W c = move(a); show(&c); free(c.name);
    return 0;
}
