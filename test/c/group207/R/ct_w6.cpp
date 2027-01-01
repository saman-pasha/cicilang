extern "C" int printf(const char *, ...);
template <class T1> void f1(T1) { } template <> void f1<int>(int) requires true { }
template <class T2> struct S2 { void f2(); }; template <> struct S2<int> { void f2() requires true { } }; template <class T2> struct S2<T2 *> { void f2() requires true { } };
template <class T3> struct S3 { void f3() requires true; }; template <> void S3<int>::f3() requires true { }
template <class T4> struct S4 { void f4() requires true; }; template <class T4> void S4<T4>::f4() requires true { }
struct S5 { template <class T5> void f5(T5) requires true { } void g5(auto x5) requires true { } struct N5 { void h5() requires true; }; };
struct S6 { friend void h6(S6) requires true; template <class T6> friend void k6(T6) requires true { } };
int go7() { auto d7 = [](int a7) requires true { }; auto e7 = [](auto x7) { auto f7 = []() requires true { }; f7(); void g7() requires true; struct L7 { void m7() requires true { } }; }; e7(1); }
int x8 requires true = 1;
auto f9() -> int requires true { return 1; } extern "C" { void g9() requires true; } extern "C" void h9() requires true { }
extern void f10() requires true, g10() requires true; static void k10() noexcept requires true { } struct Q10 { void a10() const noexcept requires true { } void b10() requires true = delete; virtual void c10() requires true { } virtual void d10() requires true = 0; Q10 &operator=(const Q10 &) requires true = default; };
int main() { return 0; }
