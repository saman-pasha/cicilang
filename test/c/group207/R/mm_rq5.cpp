#include <cstdio>
struct Len { int v; explicit Len(int x) : v(x) {} int count() const { return v; } };
struct Dd { int v; explicit Dd(int x) : v(x) { std::printf("c%d ", v); } Dd(const Dd &o) : v(o.v) { std::printf("k%d ", v); } ~Dd() { std::printf("d%d ", v); } int count() const { return v; } };
int main() { int k = ({ Len a(4); a; }).count(); int n = ({ Dd a(5); a.v++; a; }).count(); std::printf("%d %d %d %d\n", k, n, Len(Len(7)).count(), Dd(Dd(8)).count()); }
