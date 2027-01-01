#include <map>
#include <vector>
int main() { std::map<int, std::vector<int *>> m; std::vector<int *> w; { int x = 1; m[0].push_back(&x); m[1] = w; } return *m[0][0]; }
