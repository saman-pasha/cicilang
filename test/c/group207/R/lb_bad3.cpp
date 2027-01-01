#include <map>
#include <string>
#include <string_view>
int main() { std::map<int, std::string_view> m; std::string b = "b"; { std::string a = "a"; m[0] = a; m[1] = b; } return m[0].size(); }
