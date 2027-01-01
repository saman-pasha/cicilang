#include <iostream>
#include <sstream>
#include <fstream>
#include <string>
std::ostream &z = std::cout; std::ostream *zp = &std::cerr; struct W { std::ostream &o; W(std::ostream &p = std::cout) : o(p) {} }; void f(std::ostream &o) { o << "f"; } std::ostream &pick(bool b) { return b ? std::cout : std::cerr; }
int main(int n, char **) {
  std::ostream &o = std::cout; o << 1; std::ostream *p = &std::cout; std::ostream &q = *p; q << 2; static std::ostream &s = std::cout; s << 3; const std::ostream &c = std::cout; f(o); f(std::cout); z << 4;
  std::istringstream ss("5 6"); std::istream &i = n > 1 ? std::cin : ss; int a; i >> a; std::ostream &r = n ? std::cout : std::cerr; r << a; std::ios_base &b = std::cout; b.flags(std::ios::hex); std::ios &t = std::cin; W w; w.o << 255; pick(true) << (c.good() && t.good()) << '\n';
  std::ofstream of; std::ostream &k = (n > 1) ? of : std::cout; auto &m = std::cout; m << 'x'; k << "\n"; std::wostream &wo = std::wcout; std::istream &in = std::cin; return !in.good() || !wo.good(); }
