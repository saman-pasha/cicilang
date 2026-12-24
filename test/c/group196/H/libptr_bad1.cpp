// a pointer into a map's element that leaves the map's function
#include <map>
static int *f() { std::map<int, int> m{{1, 2}}; int *p = &m.find(1)->second; return p; }
int main() { return f() == nullptr; }
