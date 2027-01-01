#include <functional>
int main() { int z = 1; std::reference_wrapper<int> r = std::ref(z); { int k = 7; r = std::ref(k); } return r + 1; }
