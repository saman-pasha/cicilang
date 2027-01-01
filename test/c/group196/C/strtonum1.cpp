// numbers read from string literals by <string> (1.6.214): two prototypes of the header, of a string and of a wstring, were ambiguous
#include <string>
#include <cstdio>
int mine(long); int mine(int);
int main() {
  std::string s = "42"; const char *p = "7";
  std::printf("%d %ld %g %d %d\n", std::stoi("12"), std::stol(p), std::stod("2.5"), std::stoi(s), std::stoi("ff", nullptr, 16));
  std::printf("%s %s\n", std::to_string(3).c_str(), std::to_string(4u).c_str());
}
