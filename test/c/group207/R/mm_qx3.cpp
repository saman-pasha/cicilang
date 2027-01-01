#include <cstdio>
template <class T> struct B { typedef T ct; }; struct hb : B<char> { virtual int w(ct c) { return 1; } }; struct hc : hb { int w(ct c) { return 2; } }; int main() { hc c; hb *p = &c; printf("%d\n", p->w(3)); }
