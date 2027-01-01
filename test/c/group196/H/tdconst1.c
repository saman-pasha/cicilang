#include <stdio.h>
#include <vector.pl>
#include <string.pl>
typedef const vector<int> ints;
typedef vector<int> mints;
typedef const mints cmints;
struct holder { vector<int> v; };
typedef const struct holder chold;
static int sum(const int *p, ints *v) { return *p + (int)len(*v); }
static int sum2(const int *p, cmints *v) { return *p + (int)len(*v); }
static int sum3(const int *p, chold *h) { return *p + (int)len(h->v); }
int main(void) {
    vector<int> v;
    push(v, 1); push(v, 7);
    struct holder h; push(h.v, 9);
    const int *q = data(v);
    printf("%d %d %d %d\n", sum(q, &v), sum2(data(v) + 1, &v), sum3(data(h.v), &h), q[1]);
    ints *cv = &v; printf("%d\n", sum(q, cv));
    return 0;
}
