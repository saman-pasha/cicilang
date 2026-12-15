/* refused: a record moved whole after a function of the program stored a borrow into it, read after the source was
   freed -- what a holder holds goes with its value (1.6.153); the moved record held nothing, and the program read freed
   memory */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct rec { own char *buf; const char *name; };
static void name_it(struct rec *r, const char *s) { r->name = s; }
int main(void) {
    char *s = strdup("gone");
    struct rec r = { strdup("buf"), 0 };
    name_it(&r, s);
    struct rec q = r;
    free(s);
    printf("%s %s\n", q.buf, q.name);
    free(q.buf);
    return 0;
}
