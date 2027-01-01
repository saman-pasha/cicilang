#include <vector>
struct N { N() = delete; N(int) {} };
int main() { std::vector<N> v; v.resize(3); }
