/* A COMPOUND ASSIGNMENT OF AN ELEMENT THAT [] GIVES AS A VALUE (1.6.132), over topers2.pl's bits<K>: `b[i] |= x' is
   the call of the macro's _set_item with the element's old value under the operator; an index with an effect is read
   once. Built as C and as C++ */
#include <stdio.h>
#include <stddef.h>
#include "topers2.pl"
static int calls;
static size_t next(void) { calls++; return (size_t)calls; }
int main(void) {
    bits<12> b = { 0 };
    int k = 0;
    b[1] |= 1;
    b[2] ^= 1;
    b[2] ^= 1;
    b[3] |= 1;
    b[3] &= 0;
    b[4] += 1;
    b[k++] |= 1;
    b[k++] ^= 1;
    b[k + 4] |= k == 2;
    printf("%llx %d %d %d %d %d %d\n", b.w, b[0], b[1], b[2], b[3], b[6], k);
    b[next()] ^= 1;
    b[next() + 6] |= 1;
    printf("%llx %d\n", b.w, calls);
    bits<12> *p = &b;
    (*p)[9] |= 1;
    (*p)[9] <<= 3;
    (*p)[10] |= b[9];
    printf("%llx %d %d\n", b.w, b[9], b[10]);
    return 0;
}
