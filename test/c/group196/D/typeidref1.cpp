#include <typeinfo>
#include <cstdio>
struct B { virtual ~B() {} int x; };
void f(const std::type_info &t) { printf("%s\n", t.name()); }
int main() { B b; B &r = b; f(typeid(r)); f(typeid(int)); const auto &q = typeid(b); printf("%d %d\n", q == typeid(B), q == typeid(int)); return 0; }
