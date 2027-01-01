// a call that no member of a library's class takes, whose candidates have no note here (1.6.214)
#include <string>
void f(const std::string &s) { s.find(); }
void g(std::string &s) { s.push_back("ab", 3); }
