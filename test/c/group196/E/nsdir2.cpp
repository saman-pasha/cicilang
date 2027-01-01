extern "C" int printf(const char *, ...);
namespace lib { struct D { int id() { return 1; } }; int over(int) { return 2; } int ob = 3; enum E { ee = 4 }; }
using namespace lib;
namespace out { struct D { int id() { return 11; } }; int over(int) { return 12; } int ob = 13; enum E { ee = 14 };
int go1() { D d; return d.id(); } int go2() { return over(1); } int go3() { return ob; } int go4() { return ee; } namespace in { int go5() { D d; return d.id() + ob + ee + over(1); } } }
namespace imp { namespace d { struct D { int id() { return 21; } }; int over(int) { return 22; } int ob = 23; enum E { ee = 24 }; } using namespace d;
int go1() { D d; return d.id(); } int go2() { return over(1); } int go3() { return ob; } int go4() { return ee; } }
int main() { printf("%d %d %d %d %d\n", out::go1(), out::go2(), out::go3(), out::go4(), out::in::go5()); printf("%d %d %d %d\n", imp::go1(), imp::go2(), imp::go3(), imp::go4()); }
