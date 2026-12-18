// the unit of the key functions: the tables of K and of P are its own
#include "keytab.h"
int K::f() { return 1; }
K::~K() {}
int P::h() { return 5; }
int makeK() { Q q; return useP(&q) + q.h(); }
int sameTable(K *a) { K mine; return *(void **)a == *(void **)&mine; }   // one table in the program: the other unit's object has this unit's
