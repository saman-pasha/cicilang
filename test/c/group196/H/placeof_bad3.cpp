// a member function's address in its object, returned out of the object's function
#include <cstdio>
struct S { int v; const int *val() const { return &v; } };
static const int *f() { S l{1}; return l.val(); }
int main() { const int *q; { S l{1}; q = l.val(); } std::printf("%d\n", *q); return 0; }
