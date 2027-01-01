#include <vector>
void h(const std::vector<int> &, int) __attribute__((error("no")));
std::vector<int> gv;
int main() { h(gv, 1); return 0; }
