#include <cstdio>
#include <typeinfo>
struct S { virtual ~S() {} }; struct D : S {};
int main() { D d; S &s = d; const std::type_info *r = &typeid(s); std::printf("%s\n", r->name()); const std::type_info &q = typeid(S); std::printf("%s\n", q.name()); }
