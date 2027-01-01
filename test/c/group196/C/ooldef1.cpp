extern "C" int printf(const char *, ...);
struct M { int v; M() : v(3) { printf("M "); } M(const M &o) : v(o.v + 1) { printf("Mc "); } M &operator=(const M &o) { v = o.v + 10; printf("M= "); return *this; } ~M() { printf("~M%d ", v); } };
struct T { T(); ~T(); T(const T &); T &operator=(const T &); M m; int k = 4; };
T::T() = default; T::~T() = default; T::T(const T &) = default; T &T::operator=(const T &) = default;
int main() { T a; T b(a); a = b; printf("%d %d %d %d\n", a.m.v, b.m.v, a.k, b.k); }
