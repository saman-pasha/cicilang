// a method's volatile, in its Itanium name `V' before `K', as clang++ spells it; the asm labels call the program's own
// functions by clang++'s symbols (1.6.149)
#include <cstdio>
struct Acc { int v; int vol() volatile { return v + 1; } int cv() const volatile; int plain() { return v; } void bump() volatile { v = v + 10; } };
int Acc::cv() const volatile { return v * 2; }
namespace ns { struct Reg { unsigned r; unsigned read() const volatile { return r; } }; }
extern "C" int c_vol(volatile Acc *) __asm__("_ZNV3Acc3volEv");
extern "C" int c_cv(const volatile Acc *) __asm__("_ZNVK3Acc2cvEv");
extern "C" void c_bump(volatile Acc *) __asm__("_ZNV3Acc4bumpEv");
extern "C" unsigned c_read(const volatile ns::Reg *) __asm__("_ZNVK2ns3Reg4readEv");
int main() {
    volatile Acc a{5}; Acc b{7}; volatile Acc *p = &a; ns::Reg g{42};
    c_bump(p);
    std::printf("%d %d %d %d %d %u %u\n", a.vol(), a.cv(), c_vol(&a), c_cv(&b), b.plain(), g.read(), c_read(&g));
    return 0;
}
