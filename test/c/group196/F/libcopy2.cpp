#include <vector>
#include <memory>
struct D { int v; ~D() {} };
int main() { std::vector<std::unique_ptr<D>> v; auto w = v; return 0; }
