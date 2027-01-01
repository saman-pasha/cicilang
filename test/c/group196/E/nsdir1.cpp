extern "C" int printf(const char *, ...);
namespace { struct D { int id() { return 1; } }; int over(int) { return 2; } int ob = 3; enum E { ee = 4 }; typedef char TT; template <class T> int tf(T) { return 5; } template <class T> struct TS { int v = 6; }; }
namespace out { namespace { struct D { int id() { return 11; } }; int over(int) { return 12; } int ob = 13; enum E { ee = 14 }; typedef double TT; template <class T> int tf(T) { return 15; } template <class T> struct TS { int v = 16; }; }
int go1() { D d; return d.id(); } int go2() { return over(1); } int go3() { return ob; } int go4() { return ee; } int go5() { return sizeof(TT); } int go6() { return tf(1); } int go7() { TS<int> t; return t.v; } }
int main() { printf("%d %d %d %d %d %d %d\n", out::go1(), out::go2(), out::go3(), out::go4(), out::go5(), out::go6(), out::go7()); D d; TS<int> t; printf("%d %d %d %d %d %d %d\n", d.id(), over(1), ob, ee, (int)sizeof(TT), tf(1), t.v); }
