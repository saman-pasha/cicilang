// ... the program's to_string calls the library's, which it was, without end (1.6.218)
#include <string>
#include <cstdio>
std::string to_string(int x) { return "<" + std::to_string(x) + ">"; }
int stoi(const std::string &s) { return std::stoi(s) + 1; }
int main() { std::printf("%s %s %d %d\n", to_string(5).c_str(), std::to_string(6).c_str(), stoi("7"), std::stoi("7")); }
