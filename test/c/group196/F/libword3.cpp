#include <memory>
struct N { N(int) = delete; N() {} };
int main() { auto p = std::make_unique<N>(3); auto q = std::make_shared<N>(3); }
