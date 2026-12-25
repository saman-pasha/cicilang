// AN AGGREGATE'S BRACED TEMPORARY BY ITS NAMESPACE'S PATH, its braces nested, as an argument, a member function's object and an auto's value.
extern "C" int printf(const char *, ...);
namespace n { struct w { int k; }; struct s { int v; w x; }; struct m { int a, b; int sum() const { return a + b; } }; namespace d { struct s { int q, r; }; } }
template <class T> int show(T t) { return t.v; } template <class T> int sm(const T &t) { return t.sum(); } template <class T> int dq(T &&t) { return t.q * 10 + t.r; }
int main() { printf("%d %d %d %d %d %d\n", show(n::s{3, {4}}), show(n::s{5}), sm(n::m{1, 2}), sm(n::m{4, 5}), dq(n::d::s{6, 7}), n::m{8, 9}.sum()); auto a = n::s{1, n::w{2}}; return a.x.k; }
