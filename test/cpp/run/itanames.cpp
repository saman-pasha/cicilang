// the program's own C++ functions by clang++'s Itanium names (1.6.140): declarations with asm labels name the symbols
// that clang++ gives the program's overloads, a nested namespace's function and a class's methods -- plain, const and
// static --, so a definition by another name is an undefined symbol at the link; a direct call and a table of member
// pointers name them too; a static function keeps a name of its own, as clang++'s `_ZL2sqi' is no `_Z2sqi', which a
// definition of another name takes by its label
#include <cstdio>
int twice(int x) { return 2 * x; }
double twice(double x) { return 2.0 * x; }
namespace geo { namespace in { int depth() { return 7; } } }
struct Acc { int n; int add(int k); int get() const; static int made(int a, int b); };
int Acc::add(int k) { n += k; return n; }
int Acc::get() const { return n * 10; }
int Acc::made(int a, int b) { return a * b; }
extern "C" int c_twice_i(int) __asm__("_Z5twicei");
extern "C" double c_twice_d(double) __asm__("_Z5twiced");
extern "C" int c_depth(void) __asm__("_ZN3geo2in5depthEv");
extern "C" int c_get(const Acc *) __asm__("_ZNK3Acc3getEv");
extern "C" int c_made(int, int) __asm__("_ZN3Acc4madeEii");
static int sq(int x) { return x * x; }
extern "C" int c_negate(int) __asm__("_Z2sqi");
extern "C" int c_negate(int x) { return -x; }
typedef int (Acc::*Fn)() const;
static const Fn table[1] = { &Acc::get };
int main() {
    Acc a{4};
    a.add(1);
    std::printf("%d %g %d %d %d\n", c_twice_i(3), c_twice_d(1.5), c_depth(), c_get(&a), c_made(2, 3));
    std::printf("%d %d %d %d %d\n", twice(5), Acc::made(4, 5), (a.*table[0])(), sq(3), c_negate(3));
    return 0;
}
