// an element before the last holds the ended local's address still
#include <cstdio>
#include <vector>
int main() { int a = 1; std::vector<int *> v; { int b = 2; v.push_back(&b); v.push_back(&a); } std::printf("%d\n", *v[0]); return 0; }
