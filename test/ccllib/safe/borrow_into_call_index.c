/* <vector.pl>: `pv[0]' is `*pv' (1.6.128; the record of 0.303): over pv = &v, &pv[0] hands the vector that pv hands and
   &pv[0][0] borrows v's buffer, as data(*pv) does, and grow's push_backs may replace that buffer before grow reads
   through the borrow */
#include <stdio.h>
#include <vector.pl>
typedef struct item { int a, b; } item;
static int grow(vector<item> *v, const item *p) {
    for (int i = 0; i < 1000; i++) { item x = { i, i }; push_back(v, x); }
    return p->a;
}
int main(void) {
    vector<item> v;
    item f = { 7, 7 };
    push_back(v, f);
    vector<item> *pv = &v;
    printf("%d\n", grow(&pv[0], &pv[0][0]));
    return 0;
}
