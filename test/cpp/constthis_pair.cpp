// THE LIBRARY'S PAIR WHOSE FIRST ELEMENT IS CONST (1.6.83)
#include <utility>
struct S { int v; int f() { return 1; } };
int main() { std::pair<const S, int> p{S{1}, 2}; return p.first.f(); }
