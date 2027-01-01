// what does not throw is called plainly, so no landing pad stands for it: a noexcept function through a pointer, through a pointer to a
// member and through a table's slot, an implicit member by what it calls and std::current_exception
#include <exception>
struct G { ~G(); };
struct M { int a; M() noexcept; M(const M &) noexcept; M &operator=(const M &) noexcept; };
struct I { M m; int b; };
struct V { virtual void f() noexcept; };
int implicit_member(I &x) { G g; I y = x; I z; z = y; return y.b; }
int by_pointer(void (*p)() noexcept, void (M::*q)() noexcept, M &m) { G g; p(); (m.*q)(); return 0; }
int by_table(V &v) { G g; v.f(); return 0; }
void shipped(std::exception_ptr &p) { G g; p = std::current_exception(); }
