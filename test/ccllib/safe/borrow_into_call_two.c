/* <vector.pl>: a pointer to a pointer to the vector (1.6.128; the record of 0.303): over ppv = &pv and pv = &v, *ppv
   hands the vector that pv hands and data(**ppv) borrows v's buffer, and grow's push_backs may replace that buffer
   before grow reads through the borrow */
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
    vector<item> **ppv = &pv;
    printf("%d\n", grow(*ppv, data(**ppv)));
    return 0;
}
