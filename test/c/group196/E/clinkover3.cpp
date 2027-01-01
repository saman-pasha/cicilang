#include <cstdlib>
#include <cstring>
#include <cstdio>
struct C { double r, i; }; double abs(const C &c) { return c.r + c.i; } int strlen(const C &c) { return 5; } C div(C a, C b) { return { a.r / b.r, 0 }; } extern "C" double atof(const char *) noexcept;
namespace n { struct D { int k; }; int abs(D d) { return d.k; } int remove(D d) { return 3; } }
double abs_by_symbol(const C &) asm("_Z3absRK1C"); int abs_c(int) asm("abs"); unsigned long strlen_c(const char *) asm("strlen"); int remove_by_symbol(n::D) asm("_ZN1n6removeENS_1DE");
int main() { C c = { 1, 2 }; std::printf("%g %d %d %g %d %zu %d\n", abs(c), strlen(c), abs(-4), div(c, c).r, abs(n::D{ 3 }), strlen("abc"), remove(n::D{ 1 }));
  std::printf("%g %d %lu %d\n", abs_by_symbol(c), abs_c(-6), strlen_c("four"), remove_by_symbol(n::D{ 1 })); }
