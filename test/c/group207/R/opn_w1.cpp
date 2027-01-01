extern "C" int printf(const char *, ...);
struct V1 { int k; template <class T> int operator+(T *p) { return 1; } };
int run1() { V1 v; return v + 3; }
struct V2 { int k; int operator+(V2 a) { return 1; } template <class T> int operator+(T *p) { return 1; } };
int run2() { V2 v; return v + 3; }
struct V3 { int k; template <class T> int operator[](T *p) { return 1; } };
int run3() { V3 v; return v[3]; }
struct V4 { int k; template <class T, class U> int operator-(U a) { return 1; } };
int run4() { V4 v; return v - 3; }
struct V5 { int k; template <class T> void operator+=(T *p) { } };
int run5() { V5 v; v += 3; return 0; }
struct V6 { int k; template <class T> int operator*(T *p) { return 1; } };
template <class T> int operator*(V6 a, T *b) { return 1; }
int run6() { V6 v; return v * 3; }
struct B7 { template <class T> int operator%(T *p) { return 1; } };
struct V7 : B7 { int k; };
int run7() { V7 v; return v % 3; }
struct V8 { int k; template <class T> int operator!(); };
int run8() { V8 v; return !v; }
namespace n9 { struct V9 { int k; template <class T> int operator+(T *p) { return 1; } }; }
int run9() { n9::V9 v; int k = v + 3; return k; }
int main() { return 0; }
