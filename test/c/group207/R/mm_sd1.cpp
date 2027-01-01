#include <iostream>
#include <sstream>
static int g(std::istream &i) { int k = 0; i >> k; return k; } static void p(std::ostream &o, int k) { o << k << ';'; }
struct C { std::string part(std::istream &s, char d) const { std::string r; std::getline(s, r, d); return r; } int f(const std::string &a) const { std::stringstream s(a); std::string k = this->part(s, ':'); std::stringstream n(this->part(s, ':')); return g(n) * 10 + (int)k.size(); } };
int main() { std::stringstream s("41 x"); int k = g(s); p(s, 1); C c; std::ostringstream o; p(o, k); p(o, c.f("abc:7")); std::cout << o.str() << '\n'; }
