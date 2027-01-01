/* three units over two macro files of one type macro's name: each instance's functions and objects are its own file's */
#include <stdio.h>
#include "instfile1v.pl"
int other(void), third(void);
int main(void) { bx<int> b = {1}; int p = bx_int_get(&b), q = other(), r = third(); printf("%d %d %d %d\n", p, q, r, bx_int_made); return 0; }
