// an element of a map by its iterator, erased
#include <cstdio>
#include <map>
int main() { std::map<int, int> m{{1, 2}, {3, 4}}; auto it = m.find(3); int &v = it->second; m.erase(it); std::printf("%d\n", v); return 0; }
