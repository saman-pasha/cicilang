#include <string_view>
constexpr std::string_view v = "a message";
int main(int c, char **) { if (c > 3) __builtin_verbose_trap("cat", v.data()); return 0; }
