#include <string_view>
#include <string>
std::string_view b3(std::string_view s) { std::string t = "x"; s = t; return s.substr(0, 1); }
int main() { return b3("a").size(); }
