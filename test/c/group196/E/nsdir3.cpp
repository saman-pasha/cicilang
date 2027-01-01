extern "C" int printf(const char *, ...);
namespace lib { struct D { int id() { return 1; } }; int over(int) { return 2; } int ob = 3; enum E { ee = 4 }; }
using namespace lib;
namespace out { int g1() { D d; return d.id() + 10 * over(1) + 100 * ob + 1000 * ee; }
 namespace in { int g0() { D d; return d.id() + 10 * over(1) + 100 * ob + 1000 * ee; } }
 struct D { int id() { return 5; } };
 int g2() { D d; return d.id() + 10 * over(1) + 100 * ob + 1000 * ee; }
 int over(int a) { return a ? 6 : over(1); } int ob = 7; enum E { ee = 8 }; 
 int g3() { D d; return d.id() + 10 * over(1) + 100 * ob + 1000 * ee; }
 namespace in { int g4() { D d; return d.id() + 10 * over(1) + 100 * ob + 1000 * ee; } } }
namespace out { int g5() { D d; return d.id() + 10 * over(1) + 100 * ob + 1000 * ee; } }
namespace late { int h1() { return over(1) + ob; } using lib::over; int ob = 9; int h2() { return over(1) + ob; } }
int main() { printf("%d %d %d %d %d %d\n", out::g1(), out::in::g0(), out::g2(), out::g3(), out::in::g4(), out::g5()); printf("%d %d\n", late::h1(), late::h2()); }
