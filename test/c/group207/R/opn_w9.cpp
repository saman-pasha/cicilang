extern "C" int printf(const char *, ...);
struct W1 { };
struct V1 { int k; bool operator==(W1 p) { return 1; } bool operator==(int *p) { return 1; } };
struct D1 : V1 { int j; };
int run1() { const V1 c{}; const D1 d{}; D1 e; W1 w; bool a = c == w; bool b = w == c; bool x = w == d; bool y = d == w; bool z = e == 3; bool u = 3 == e; return 0; }
struct W2 { };
struct V2 { int k; bool operator==(W2 &p) { return 1; } };
int run2() { V2 v; const W2 w{}; bool a = v == w; bool b = w == v; bool c = W2{} == v; return 0; }
struct W3 { };
struct V3 { int k; friend bool operator==(V3 &a, W3 b) { return 1; } friend bool operator==(V3 a, int *b) { return 1; } };
int run3() { const V3 v{}; W3 w; bool a = v == w; bool b = w == v; bool c = v == 3; bool d = 3 == v; bool e = v == 1.5; return 0; }
struct W4 { };
struct V4 { int k; };
template <class T> bool operator==(V4 a, T *b) { return 1; }
template <class T> bool operator!=(V4 a, T *b) { return 1; }
template <class T, class U> bool operator==(T *a, U *b) { return 1; }
int run4() { V4 v; bool a = v == 3; bool b = 3 == v; bool c = v != 3; return 0; }
struct W5 { };
struct V5 { int k; int operator<=>(V5 p) const { return 1; } int operator<=>(W5 p) { return 1; } };
int run5() { V5 v; int e = v <=> 3; return 0; }
struct W6 { };
struct V6 { int k; int operator<=>(V6 p) const { return 1; } int operator<=>(W6 p) { return 1; } };
int run6() { V6 v; int f = 3 <=> v; return 0; }
struct V7 { int k; };
int run7() { V7 v; int f = 3 <=> v; int g = v <=> v; return 0; }
struct V8 { int k; };
int operator<=>(V8 a, int *b) { return 1; }
int run8() { V8 v; int f = 3 <=> v; int g = v <=> v; return 0; }
struct V9 { int k; int operator<=>(int p) const { return k - p; } };
int run9() { V9 v{3}; return (3 <=> v) + (v <=> 2); }
struct V10 { int k; };
int operator<=>(V10 a, int b) { return a.k - b; }
int run10() { V10 v{3}; return (3 <=> v) + (v <=> 2); }
struct V11 { int k; int operator<=>(int p) const { return k - p; } };
int run11() { V11 v{3}; return (3 < v) + 2 * (v < 4) + 4 * (3 >= v) + 8 * (4 > v); }
struct W12 { };
struct V12 { int k; friend bool operator==(V12 &a, W12 b) { return 1; } friend bool operator==(V12 a, int *b) { return 1; } };
int run12() { V12 v{}; bool e = v == 1.5; return 0; }
struct W13 { };
struct V13 { int k; };
bool operator==(V13 &a, W13 b) { return 1; }
bool operator==(V13 a, int *b) { return 1; }
int run13() { V13 v{}; bool e = v == 1.5; return 0; }
struct W14 { };
struct V14 { int k; };
bool operator==(V14 a, W14 b) { return 1; }
bool operator==(V14 a, int *b) { return 1; }
int run14() { const V14 v{}; bool e = v == 1.5; return 0; }
int main() { return 0; }
