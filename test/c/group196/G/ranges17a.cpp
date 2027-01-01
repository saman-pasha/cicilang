#include <algorithm>
int main() { int v[2] = {2, 1}; std::ranges::sort(v); return v[0] - 1; }
