#include <cstdio>
#include <vector>
#include <memory>
struct D { int v; ~D() { printf("-%d ", v); } };
std::vector<std::unique_ptr<D>> mk() { std::vector<std::unique_ptr<D>> r; r.push_back(std::make_unique<D>(D{1})); r.emplace_back(new D{2}); return r; }
int main() { auto v = mk(); auto w = std::move(v); w.insert(w.begin(), std::make_unique<D>()); w.erase(w.begin()); printf("%zu %d\n", w.size(), w[1]->v); }
