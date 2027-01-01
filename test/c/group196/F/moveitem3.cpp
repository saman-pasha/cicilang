#include <cstdio>
#include <utility>
struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; } ~Tr() { } };
int main() { Tr c(1); auto l = [x = std::move(c)]() mutable { return std::move(x); }; Tr m = l(); printf("%d %d\n", c.id, m.id); }
