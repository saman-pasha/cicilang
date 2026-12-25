// the library's const references to numbers and pointers
#include <algorithm>
#include <cstdio>
#include <string>
#include <vector>
int main() { long l = 6; short h = 7; char ar[] = "arr"; std::vector<const char *> v; v.push_back("q"); v.push_back(ar); std::vector<int> w{1, 2}; w.push_back(l); w.push_back('c'); w.insert(w.begin(), h); printf("%zu %zu %d %d\n", v.size(), w.size(), w[0], (int) std::count(w.begin(), w.end(), 99L)); std::string s = "a"; s += 'b'; s.push_back(99); printf("%s %d\n", s.c_str(), std::max<int>(3, h)); return 0; }
