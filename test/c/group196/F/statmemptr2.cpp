// a constexpr static pointer to a data member at offset 0 is not null (1.6.214)
extern "C" int printf(const char *, ...);
struct A { int v; int f() { return v; } }; struct R { static constexpr int A::*pm = &A::v; static constexpr int A::*np = nullptr; }; constexpr A ca{6}; static_assert(ca.*R::pm == 6); static_assert(R::np == nullptr); int main() { A a{5}; printf("%d\n", a.*R::pm); }
