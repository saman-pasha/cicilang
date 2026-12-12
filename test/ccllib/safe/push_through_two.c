/* <vector.pl>: a borrow of the buffer read after a push_back through a pointer to a pointer to the vector (1.6.128): the
   push may replace the buffer that p borrows */
#include <stdio.h>
#include <vector.pl>
typedef struct item { int a, b; } item;
int main(void) {
    vector<item> v;
    item f = { 7, 7 };
    push_back(v, f);
    vector<item> *pv = &v;
    vector<item> **ppv = &pv;
    const item *p = data(**ppv);
    push_back(*ppv, f);
    printf("%d\n", p->a);
    return 0;
}
