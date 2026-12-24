#include <stdio.h>
#include <stdlib.h>
#include <string.pl>
#include <vector.pl>
typedef struct rec { int n; string name; const char *who; } rec;
struct s { own char *p; int k; };
struct r { int n; struct s name; };
static struct s ms(int k) { struct s x = {(char *)malloc(3), k}; return x; }
static struct r mr(void) { return (struct r){3, ms(1)}; }
static void take(struct r a) { printf("%d %d\n", a.n, a.name.k); free(a.name.p); }
static rec mk(const char *w) { return (rec){3, "abc", w}; }
static rec mk2(int n) { string t = "a longer text than sixteen bytes"; return (rec){.who = "you", .name = move(t), .n = n}; }
int main(void) {
    rec a = mk("me"); printf("%s %d %s\n", c_str(a.name), a.n, a.who); a = mk2(4); printf("%s %d %s\n", c_str(a.name), a.n, a.who);
    vector<rec> v; const char *w = "it"; push(v, (rec){5, "def", w}); push(v, (rec){6, to_string(7), w}); printf("%zu %d %s %s\n", len(v), v[0].n, c_str(v[1].name), v[1].who);
    struct r b = mr(); printf("%d\n", b.n); take(b); take((struct r){4, ms(2)}); struct r c = {5, ms(3)}; free(c.name.p); struct s z = ms(4); struct r d = {6, z}; take(d);
    return 0; }
