extern "C" int printf(const char *, ...);
struct V1 { int k; };
int f1(V1 a) { return a < 3; }
bool operator<(V1 a, int b) { return 1; }
int run1() { return f1(V1{1}); }
struct V2 { int k; int m() { return *this < 3; } };
bool operator<(V2 a, int b) { return 1; }
int run2() { return V2{1}.m(); }
struct V3 { int k; };
bool operator<(V3 a, int *b) { return 0; }
int f3(V3 a) { return a < 3; }
bool operator<(V3 a, int b) { return 1; }
int run3() { return f3(V3{1}); }
struct V4 { int k; V4(int); };
int f4(V4 a) { return a < 3; }
template <class T> bool operator<(V4 a, T b) { return 1; }
int run4() { return f4(V4{1}); }
namespace n5 { struct V5 { int k; }; }
int f5(n5::V5 a) { return -a; }
namespace n5 { int operator-(V5 a) { return 1; } }
int run5() { return f5(n5::V5{1}); }
struct V6 { int k; };
int f6(V6 a) { return a < 3; }
bool operator<(V6 a, int b);
bool operator<(V6 a, int b) { return 1; }
int run6() { return f6(V6{1}); }
struct V7 { int k; };
bool g7 = V7{1} < 3;
bool operator<(V7 a, int b) { return 1; }
int run7() { return g7; }
struct V8 { int k; };
int run8() { V8 v{1}; v++; v--; ++v; --v; return 0; }
int main() { return 0; }
