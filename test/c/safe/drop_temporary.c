/* AUTODROP (0.262): a call's value whose type has a drop, thrown away in a type macro's own text, which nothing drops (1.6.214: the
   program's own is dropped at the end of its full expression, test/c/group196/I/temps.c) */
#include <stdio.h>
#include <stdlib.h>
#include "droptemp.pl"
int main(void) {
    box1<int> b = box1_int_make(4); waste(b, 5);
    return 0;
}
