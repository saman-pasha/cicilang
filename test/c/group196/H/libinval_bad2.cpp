// an erased iterator
#include <cstdio>
#include <list>
int main() { std::list<int> l{1, 2, 3}; auto it = l.begin(); l.erase(it); std::printf("%d\n", *it); return 0; }
