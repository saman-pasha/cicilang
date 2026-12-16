// A DESTRUCTOR DECLARED noexcept(false) AND THE DEFER RULE (1.6.155): its delete with no owner live, an owner that a defer
// frees beside it, and a plain destructor's delete
#include <cstdio>
struct T { int k; ~T() noexcept(false) { if (k) throw 1; } };
struct Q { int k; ~Q() { } };
void f() { throw 2; }
struct Q2 { int k; ~Q2() { k = 0; } };
int plain() { Q2 *a = new Q2{3}; own int *p = new int(4); delete a; int r = *p; delete p; return r; }
int main() { T *t = new T{0}; delete t; own int *p = new int(3); defer(p) { delete p; } Q *q = new Q{1}; delete q; T *u = new T{0}; delete u; try { f(); } catch (int) {} std::printf("%d %d\n", *p, plain()); return 0; }
