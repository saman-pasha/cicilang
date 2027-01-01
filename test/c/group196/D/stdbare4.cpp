// ... and names that the program's own header writes
#include <string>
#include <vector>
#include "stdbare3.h"
struct D : B { string f() { string s = 3; vector<int> v{4}; return s + v.t; } };
int main() { std::string s = "a"; std::vector<int> w; return D().f() - 7 + s.size() - 1 + w.size(); }
