// the characters of a string that grew
#include <cstdio>
#include <string>
int main() { std::string s = "a"; const char *c = s.c_str(); s.append(100, 0x62); std::printf("%d\n", c[0]); return 0; }
