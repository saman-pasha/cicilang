extern "C" int printf(const char *, ...);
struct W1 { };
int f1(W1 a) { return 1; } int f1(int *a) { return 1; } int f1(int a, int b) { return 2; }
template <class T> int f1(T *a) { return 1; } template <class T, class U> int f1(U a) { return 1; } template <class T> int f1(T a, T *b) { return 2; }
int run1() { int c = f1<int, int, int>(3); int d = f1<3>(3); int e = f1<int>(3, 4); return 0; }
struct W2 { };
struct V2 { int k; int f(W2 a) { return 1; } template <class T> int f(T *a) { return 1; } template <int N> int f(int a, int b) { return N; } static int g(W2 a) { return 1; } template <class T> static int g(T *a) { return 1; } int h() { return f<int>(3); } };
int run2() { V2 v; int c = v.f<int>(3); int d = v.f<3>(3); int e = V2::g<int>(4); V2 *p = &v; int g = p->f<int, int>(3); return 0; }
struct V3 { int k; template <class T> int f(T *a) { return 1; } int h() { return f<int>(3); } };
int run3() { V3 v; return v.h(); }
struct V4 { int k; template <class T> static int g(T *a) { return 1; } };
int run4() { int e = V4::g<int>(4); return 0; }
template <class T> int f5(T *a) { return 1; }
int run5() { int e = f5<int>(4); return 0; }
namespace n6 { template <class T> int f(T *a) { return 1; } }
int run6() { int e = n6::f<int>(4); return 0; }
struct V7 { int k; template <class T> static int g(T *a) { return 1; } template <class T> static int g(T a, T b) { return 1; } int h() { return g<int>(4); } int i() { return V7::g<int>(4); } int j() { return this->g<int>(4); } };
int run7() { int e = V7::g<int>(4); V7 v; int f = v.g<int>(4); return 0; }
template <class T> struct V8 { T k; template <class U> static int g(U *a) { return 1; } int h() { return g<int>(4); } int i() { return V8::template g<T>(4); } int j() { return this->template g<T>(4); } };
int run8() { V8<int> v; v.h(); v.i(); v.j(); return 0; }
struct W9 { };
struct V9 { int k; V9 &operator=(W9 p) { return *this; } V9 &operator=(int *p) { return *this; } template <class T> V9 &operator=(T *p) { return *this; } };
int run9() { V9 v; v = 3; return 0; }
struct W10 { };
struct V10 { int k; template <class T> int f(T *a) { return 1; } template <class T, class U> int f(U a) { return 1; } template <class T> int f(T a, T b = 1) const { return 1; } int f(W10 a) { return 1; } int f(int *a) { return 1; } int f(int a, int b) { return 2; } template <class T> int f(T a, T *b) { return 2; } };
int run10() { const V10 v{1}; int a = v.f<int, int, int>(3); int b = v.f<3>(3); V10 w; int c = w.f<int, int, int>(3); int d = w.f<3>(3); return 0; }
int main() { return 0; }
