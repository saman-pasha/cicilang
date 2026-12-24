struct Z { typedef unsigned size_type; size_type mm; struct { size_type an; }; }; template <class T> struct Y { typedef unsigned long lt; lt q; int f(int i) { return i < q; } };
int f(int i, Z &z, Z *p, Y<int> &y) {
 bool b = i < z.mm;
 b = i < p->mm;
 b = i < y.q;
 b = i < z.an;
 return b + y.f(1); }
