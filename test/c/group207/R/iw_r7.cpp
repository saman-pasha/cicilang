#include <string>
#include <string_view>
using std::operator""sv; using std::literals::string_literals::operator""s;
int main() { return "one"sv.size() + "ab"s.size() - 5; }
