// the same over the library's vector and string
#include <cstdio>
#include <string>
#include <vector>
int main() { const std::vector<int> &v = {1, 2}; const std::vector<int> &w = {3}; std::string &&s = {"ab"}; std::printf("%zu %zu %s\n", v.size(), w.size(), s.c_str()); return 0; }
