/* <unordered_set.pl>: an unordered set of a parameter's borrow returned with no tie of the result (1.6.153) */
#include <stdio.h>
#include <string.h>
#include <unordered_set.pl>
static unsigned long text_hash(const char *s) { unsigned long h = 5381; while (*s) h = h * 33 + (unsigned char)*s++; return h; }
static int text_eq(const char *a, const char *b) { return strcmp(a, b) == 0; }
static unordered_set<const char *, text_hash, text_eq> one(const char *a) {
    unordered_set<const char *, text_hash, text_eq> u;
    insert(u, a);
    return u;
}
int main(void) {
    unordered_set<const char *, text_hash, text_eq> u = one("lit");
    printf("%zu\n", len(u));
    return 0;
}
