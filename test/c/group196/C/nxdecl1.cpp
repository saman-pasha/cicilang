// A FUNCTION THAT THE PROGRAM DECLARES ALONE MAY THROW (1.6.214; [expr.unary.noexcept]/3): `noexcept(g())' over `int g();' was true, with no word; the C library's own word is its header's
#include <cstdio>
#include <cstdlib>
#include <cstring>
namespace ns { int fw(); int fd() { return 1; } int fq() noexcept; namespace in { int fi(); } }
extern int gw(); int gd() { return 1; } int gq() noexcept; extern "C" int ew(int); extern "C" int eq() noexcept; extern "C" { int fw2(int); } static int sf(); static int sf() { return 1; } int gn() noexcept(false); int gt() throw();
struct A { int m() { return noexcept(gw()) * 4 + noexcept(gq()) * 2 + noexcept(ns::fw()); } void s() noexcept(noexcept(gw())) {} void t() noexcept(noexcept(gq())) {} };
int main() {
  bool a[] = { noexcept(ns::fw()), noexcept(ns::fd()), noexcept(ns::fq()), noexcept(ns::in::fi()), noexcept(gw()), noexcept(gd()), noexcept(gq()), noexcept(ew(1)), noexcept(eq()), noexcept(fw2(1)), noexcept(sf()), noexcept(gn()), noexcept(gt()), noexcept(::gw()), noexcept(::ns::fw()), noexcept(gq() + gw()) };
  bool b[] = { noexcept(std::printf("")), noexcept(std::strlen("")), noexcept(std::abort()), noexcept(std::qsort(nullptr, 0, 0, nullptr)), noexcept(std::getenv("")), noexcept(std::free(nullptr)) };
  for (bool x : a) printf("%d", x); printf("\n"); for (bool x : b) printf("%d", x); printf("\n"); A o; printf("%d %d %d\n", o.m(), noexcept(o.s()), noexcept(o.t())); return 0;
}
