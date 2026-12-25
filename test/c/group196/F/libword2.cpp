#include <vector>
struct N { N() = delete; N(int, int) {} };
int main() { std::vector<N> v(3); }
