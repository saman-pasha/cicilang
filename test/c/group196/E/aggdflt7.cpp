#include <vector>
extern "C" int printf(const char *, ...);
struct Opt { std::vector<int> v = {1, 2, 3}; int n = (int)v.size(); };
Opt g1{}; 
int main() { Opt l{}; printf("%zu %d %d\n", g1.v.size(), g1.n, l.n); }
