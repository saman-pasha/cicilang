#include "keyd0.h"
int K::f() { return z; }
L::~L() {}
int other() { K *k = new K; int r = k->f(); delete k; return r; }
