#include <cstdio>
#include <typeinfo>
struct S { virtual ~S() {} }; struct D : S {};
const std::type_info *gt = &typeid(int);
const std::type_info *pick(S &s) { return &typeid(s); }
const char *nm(S &s) { return typeid(s).name(); }
int main() { const std::type_info *a, *b; { a = &typeid(S); } b = &typeid(D); D d; const std::type_info *c = pick(d); std::printf("%d %d %d %s\n", *a == *b, *b == *c, gt == &typeid(int), nm(d)); const char *n; { n = typeid(S).name(); } const std::type_info &r = typeid(d); const char *k = r.name(); const char *q = a->name(); std::printf("%s %s %s\n", n, k, q); }
