// std::match_results's own format, called by its name in a class derived from it, is no global macro's (1.6.219)
#include <cstdio>
#include <regex>
#include <string>
struct M : std::smatch { std::string f() const { return format("[$0]"); } };
int main() { std::string s = "abc"; M m; std::regex_search(s, m, std::regex("b")); std::printf("%s\n", m.f().c_str()); return 0; }
