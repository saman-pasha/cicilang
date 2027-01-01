#include <string_view>
#include <string>
std::string_view b2(std::string s) { return std::string_view(s).substr(1); }
int main() { return b2("a").size(); }
