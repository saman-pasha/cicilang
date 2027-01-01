#include "tikey.h"
int K::f() { return 1; } int M2::g() { return 5; } int V::f() { return 6; }
const char *n1() { return typeid(L).name(); }
int t1(K *k) { L *l = dynamic_cast<L *>(k); return l ? l->w : 0; }
void th(int k) { if (k == 0) throw K(); if (k == 1) throw L(); if (k == 2) throw V(); throw W(); }
const std::type_info &ti(int k) { return k == 0 ? typeid(K) : k == 1 ? typeid(L) : k == 2 ? typeid(V) : typeid(W); }
