extern "C" int printf(const char *, ...);
struct V1 { int k; template <class T> int f(T a) { return 1; } };
int run1() { const V1 v{1}; return v.f(3); }
struct V2 { int k; template <class T> int f(T a) { return 1; } template <class T> int f(T a) const { return 2; } };
int run2() { const V2 v{1}; V2 w{1}; return v.f(3) * 10 + w.f(3); }
struct V3 { int k; template <class T> int f(T a) { return 1; } int f(int a) const { return 2; } };
int run3() { const V3 v{1}; V3 w{1}; return v.f(3) * 10 + w.f(3); }
struct V4 { int k; template <class T> int operator()(T a) { return 1; } };
int run4() { const V4 v{1}; return v(3); }
struct V5 { int k; template <class T> int operator[](T a) { return 1; } };
int run5() { const V5 v{1}; return v[3]; }
struct V6 { int k; template <class T> int operator+(T a) { return 1; } };
int run6() { const V6 v{1}; return v + 3; }
struct V7 { int k; template <class T> int f(T a) { return 1; } int g() const { return f(3); } };
int run7() { const V7 v{1}; return v.g(); }
struct V8 { int k; template <class T> int f(T a) { return 1; } };
int g8(const V8 &v, const V8 *p) { return v.f(3) + p->f(3); }
int run8() { V8 v{1}; return g8(v, &v); }
struct V9 { int k; template <class T> int f(T a) { return 1; } };
int run9() { const V9 v{1}; return v.f<int>(3); }
struct V10 { int k; template <class T> static int f(T a) { return 1; } };
int run10() { const V10 v{1}; return v.f<int>(3) + v.f(2); }
struct V11 { int k; template <class T> int f(T a) & { return 1; } template <class T> int f(T a) && { return 2; } };
int run11() { V11 v{1}; return v.f<int>(3) * 10 + V11{1}.f(2); }
struct V12 { int k; };
template <class T> int g12(V12 a, T *b) { return 1; }
int run12() { V12 v; return g12(v, 3); }
struct V13 { int k; };
template <class T> int operator*(V13 a, T *b) { return 1; }
int run13() { V13 v; return v * 3; }
struct V14 { int k; };
template <class T> int operator*(const V14 &a, T *b) { return 1; }
template <class T> int operator*(T *b, const V14 &a) { return 1; }
int run14() { V14 v; return v * 3 + 3 * v; }
struct V15 { int k; };
template <class T> int operator*(T a, T b) { return 1; }
int run15() { V15 v; return v * 3; }
int main() { return 0; }
