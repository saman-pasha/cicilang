#include <optional>
#include <memory>
struct N { N() = delete; N(int, int) {} };
int main() { auto p = std::make_unique<N>(); }
