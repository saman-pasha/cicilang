extern "C" int printf(const char *, ...);
struct W1 { };
struct V1 { int k; int operator*(int *p) { return 1; } int operator*(W1 p) const { return 1; } int operator*(V1 p) { return 1; } };
int operator*(V1 a, W1 b) { return 1; }
int operator*(W1 a, V1 b) { return 1; }
int run1() { V1 v; return v * 3; }
struct W2 { };
struct V2 { int k; int operator[](int *p) { return 1; } int operator[](W2 p) const { return 1; } };
int run2() { const V2 v{1}; return v[3]; }
struct W3 { };
struct V3 { int k; int operator*(int *p) { return 1; } template <class T> int operator*(T *p) { return 1; } int operator*(W3 p) const { return 1; } };
template <class T> int operator*(V3 a, T *b) { return 1; }
int operator*(W3 a, V3 b) { return 1; }
int run3() { V3 v; return v * 3; }
struct V4 { int k; template <class T> int operator[](T *p) { return 1; } int operator[](V4 b) { return 1; } template <class T> int operator[](T (*p)()) { return 1; } };
int run4() { V4 v; return v[3]; }
struct V5 { int k; template <class T> int operator()(T *p) { return 1; } int operator()(V5 b) { return 1; } int operator()(int a, int b) { return 1; } };
int run5() { V5 v; return v(3); }
struct V6 { int k; template <class T> int operator-(T *p) { return 1; } template <class T> V6 &operator=(T *p) { return *this; } };
int run6() { V6 v; v = 3; return 0; }
struct B7 { int operator*(int *p) { return 1; } template <class T> int operator*(T *p) { return 1; } };
struct V7 : B7 { int k; };
int run7() { V7 v; return v * 3; }
struct W8 { };
struct V8 { int k; friend bool operator<(V8 &a, W8 b) { return 1; } friend bool operator<(V8 a, int *b) { return 1; } };
int run8() { const V8 v{}; W8 w; bool a = v < w; return 0; }
struct W9 { };
struct V9 { int k; friend bool operator<(V9 &a, W9 b) { return 1; } friend bool operator<(V9 a, int *b) { return 1; } int g() { return 1; } };
int run9() { const V9 v{}; W9 w; bool a = v < w; return 0; }
struct W10 { };
struct V10 { int k; friend bool operator<(V10 &a, W10 b) { return 1; } template <class T> friend bool operator<(V10 a, T *b) { return 1; } int g() { return 1; } };
int run10() { const V10 v{}; W10 w; bool a = v < w; return 0; }
struct W11 { };
struct V11 { int k; friend int f(V11 &a, W11 b) { return 1; } friend int f(V11 a, int *b) { return 1; } int g() { return 1; } };
int run11() { const V11 v{}; W11 w; int a = f(v, w); return 0; }
struct W12 { };
template <class U> struct V12 { U k; friend int f(V12 &a, W12 b) { return 1; } friend int f(V12 a, U *b) { return 1; } friend bool operator<(V12 a, U *b) { return 1; } };
int run12() { const V12<int> v{}; W12 w; int a = f(v, w); bool b = v < w; return 0; }
int main() { return 0; }
