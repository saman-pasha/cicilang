/* what the rules of containers of borrows keep (1.6.153; the owner's decision of 2026-12-15): a source freed after the
   container's last use, or after clear() let go of what it held; parameters pushed into a local vector and a vector
   filled by a function through its address; a vector moved whole and assigned whole; a result tied to its parameter,
   made and assigned; a conditional of a literal and a local; and an unordered set of borrows, which names its hash and
   its equality, by the texts' letters */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
#include <unordered_set.pl>
static unsigned long text_hash(const char *s) { unsigned long h = 5381; while (*s) h = h * 33 + (unsigned char)*s++; return h; }
static int text_eq(const char *a, const char *b) { return strcmp(a, b) == 0; }
static size_t count_x(const char *a, const char *b) {
    vector<const char *> v;
    push(v, a); push(v, b);
    size_t n = 0;
    for (size_t i = 0; i < len(v); i++) n += v[i][0] == 'x';
    return n;
}
static void fill(vector<const char *> *v, const char *a) { push(*v, a); }
static vector<const char *> with_lit(const char *a) tie a {
    vector<const char *> v;
    push(v, a); push(v, "lit");
    return v;
}
int main(int argc, char **argv) {
    (void)argv;
    char *s = strdup("heap");
    vector<const char *> v;
    push(v, s); push(v, "lit");
    printf("last use: %zu %s %s\n", len(v), v[0], v[1]);
    clear(v);
    free(s);
    push(v, "again");
    printf("after clear: %zu %s\n", len(v), v[0]);
    char buf[8] = "xyz";
    vector<const char *> w;
    fill(&w, buf); fill(&w, "lit");
    printf("params: %zu %zu %s %s\n", count_x(buf, "xa"), len(w), w[0], w[1]);
    vector<const char *> m = w;
    printf("moved: %zu %s\n", len(m), m[0]);
    vector<const char *> t = with_lit(buf);
    printf("tied: %zu %s %s\n", len(t), t[0], t[1]);
    t = with_lit("other");
    printf("tied again: %s\n", t[0]);
    const char *p = argc > 5 ? "lit" : buf;
    printf("cond: %s\n", p);
    unordered_set<const char *, text_hash, text_eq> u;
    insert(u, buf); insert(u, "lit"); insert(u, "xyz");
    char probe[8] = "lit";
    printf("uset: %zu %d %d\n", len(u), contains(u, probe), contains(u, "none"));
    return 0;
}
