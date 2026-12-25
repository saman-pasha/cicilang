// typeid's operand of a type that is not polymorphic is not evaluated: no body of a template is made ([expr.typeid]/4; 1.6.214)
#include <typeinfo>
#include <cstdio>
struct N { N(int) {} }; template <class U> int fi(U u) { return u.none; }
int main() { const std::type_info &t = typeid(fi(N(1))); std::printf("%d\n", t == typeid(int)); if (typeid(fi(N(2))) == typeid(int)) std::printf("y\n"); return 0; }
