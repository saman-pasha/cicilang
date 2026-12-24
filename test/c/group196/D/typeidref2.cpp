#include <typeinfo>
struct B { virtual ~B() {} int x; };
const std::type_info &g() { return typeid(int); }
int main() { const auto &ti = typeid(int); return ti == g() ? 0 : 1; }
struct Holder { const std::type_info &t; Holder() : t(typeid(double)) {} };
bool same(const Holder &h) { const std::type_info &u = h.t; return u == typeid(double); }
