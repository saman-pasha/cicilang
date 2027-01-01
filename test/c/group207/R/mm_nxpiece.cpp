#include <map>
#include <cstdio>
struct S { int v; S(int x = 0) : v(x) { throw 1; } S(const S &o) : v(o.v) {} ~S() {} };
int main() { std::map<int, S> g; try { g[1]; } catch (int e) { printf("e%d %zu\n", e, g.size()); } try { g.try_emplace(2); } catch (int e) { printf("f%d\n", e); } try { g.emplace(2, 3); } catch (int e) { printf("g%d\n", e); } return 0; }
