extern "C" int printf(const char *, ...);
int go1(){ auto d1 = []()
   requires
     true { };
  auto e1 = [](auto a1) requires true { };
  auto f1 = []<class T1>() requires true { };
  auto g1 = [](int a1) -> int requires (sizeof(a1) == 4) { return 1; }; }
template <class T2> void f2(T2 t2) { auto d2 = []() requires true { }; d2(); auto e2 = []() requires (sizeof(T2) == 4) { }; e2(); }
int go2() { f2(1); }
struct S3 { int m3 = [](int a3) requires true { return a3; }(1); };
void f4() requires true { } int go4() { f4(); }
void f5() requires true; int go5() { f5(); }
struct S6 { void f6() requires true { } int g6() requires (sizeof(int) == 4); S6() requires true { } ~S6() requires true { } friend void h6(S6) requires true { } static int k6() requires true { return 1; } operator int() requires true { return 1; } }; int go6() { S6 s6; s6.f6(); }
template <class T7> struct S7 { void f7() requires true { } int g7() requires (sizeof(T7) == 4); S7() requires true { } friend void h7(S7) requires true { } struct N7 { void f7() requires true { } }; }; int go7() { S7<int> s7; s7.f7(); }
void f8(auto a8) requires true { } void g8(int a8, auto b8) requires (sizeof(a8) == 4); int go8() { f8(1); }
int go9() { void f9() requires true; struct L9 { void m9() requires true { } }; }
namespace n10 {
  int f10(int a10)
    requires (sizeof(a10) == 4)
  { return a10; }
}
int go10() { return n10::f10(0); }
int main() { return 0; }
