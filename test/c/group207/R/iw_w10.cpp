#include <string_view>
#include <string>
int main() { auto a = "one"sv; auto b = "two"s;
  return a.size() - b.size(); }
