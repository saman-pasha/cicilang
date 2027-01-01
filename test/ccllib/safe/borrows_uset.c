/* <unordered_set.pl>: an unordered set of borrows, which names its hash and its equality, used after a source was freed
   (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unordered_set.pl>
static unsigned long text_hash(const char *s) { unsigned long h = 5381; while (*s) h = h * 33 + (unsigned char)*s++; return h; }
static int text_eq(const char *a, const char *b) { return strcmp(a, b) == 0; }
int main(void) {
    char *s = strdup("gone");
    unordered_set<const char *, text_hash, text_eq> u;
    insert(u, s);
    free(s);
    printf("%d\n", contains(u, "gone"));
    return 0;
}
