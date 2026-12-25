// two arrays compared at C++26: ill-formed (P2865)
struct S { int m[2]; } s, *p; int a[2], b[2];
bool u() { return s.m == p->m; }
bool v() { return a != s.m; }
bool w() { return +a == +b; }
