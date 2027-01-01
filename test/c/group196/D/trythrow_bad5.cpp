#include <map>
int f(int k) { std::map<int, int> m; int *p = nullptr; try { p = new int(1); m[1] = k; delete p; } catch (...) { return 1; } return m.size(); }
int main() { return f(1); }
