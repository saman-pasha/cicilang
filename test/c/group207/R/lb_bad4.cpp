#include <functional>
#include <vector>
int main() { std::vector<std::function<int(int)>> t(1); { int k = 7; t[0] = [&k](int x) { return x + k; }; } return t[0](5) + 10; }
