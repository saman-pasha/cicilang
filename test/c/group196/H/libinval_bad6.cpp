// a view of a string that was assigned
#include <cstdio>
#include <string>
#include <string_view>
int main() { std::string s(40, 0x61); std::string_view v = s; s = std::string(4000, 0x62); std::printf("%d\n", v[0]); return 0; }
