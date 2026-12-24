/* an object that owns copied out of a place that reads it through its own address, or through a pointer of a statement expression's block (1.6.214) */
#include "../../run/tvector.pl"
#include <stdio.h>
#include <stdlib.h>
int f1(void) { vector<int> a; push(a, 1); vector<int> c = *&a; return (int)len(c); }
int f2(void) { vector<int> a; push(a, 1); vector<int> c = (&a)[0]; return (int)len(c); }
int f3(void) { vector<int> a; push(a, 1); vector<int> c = ({ vector<int> *q = &a; *q; }); return (int)len(c); }
int f4(void) { vector<int> a; push(a, 1); vector<int> c = ({ a; }); return (int)len(c); }
int main(void) { return f4() - 1; }
