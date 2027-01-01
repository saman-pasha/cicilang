/* ... through a pointer of a statement expression's block (1.6.214) */
#include "../../run/tvector.pl"
#include <stdio.h>
#include <stdlib.h>
int f3(void) { vector<int> a; push(a, 1); vector<int> c = ({ vector<int> *q = &a; *q; }); return (int)len(c); }
int main(void) { return f3() - 1; }
