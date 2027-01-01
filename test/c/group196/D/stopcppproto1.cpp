int p1()
int p2(int a)
int p3(int) noexcept
extern int p4(double)
static_assert(1)
namespace n { int x; int c }
extern "C" { int y }
namespace m { }
using namespace m
;
using n::x
;
extern int p6(double)
template <class T> T p5(T a)
;
int last() { return undecl; }
