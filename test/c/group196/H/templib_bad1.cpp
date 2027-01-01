// the characters of a temporary string, read after its statement
#include <cstdio>
#include <string>
int main() { std::string t = "ab"; const char *s = std::string(t).c_str(); std::puts(s); return 0; }
