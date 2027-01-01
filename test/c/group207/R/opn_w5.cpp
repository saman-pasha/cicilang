extern "C" int printf(const char *, ...);
namespace n1 { struct W1 { int a; }; bool operator==(W1 a, W1 b) { return 1; } bool operator==(W1 a, int *b) { return 1; } template <class T> bool operator==(W1 a, T *b) { return 1; } }
struct V1 { int k; };
bool operator==(V1 a, int *b) { return 1; }
int run1() { V1 v; n1::W1 w; bool a = v == 3; bool b = w == 3; bool c = w == v; return 0; }
struct W2 { int a; friend bool operator==(W2 a, int *b) { return 1; } template <class T> friend bool operator==(W2 a, T *b) { return 1; } };
struct V2 { int k; friend bool operator==(V2 a, int *b) { return 1; } friend bool operator<(V2 a, int *b) { return 1; } };
int run2() { V2 v; W2 w; bool a = v == 3; bool b = w == 3; bool c = w == v; bool d = v < 3; bool e = w < v; return 0; }
namespace n3 { struct W3 { int a; }; }
bool operator<(n3::W3 a, int *b) { return 1; }
namespace m3 { bool operator<(int a, n3::W3 *b) { return 1; } bool g(n3::W3 a) { return a < 3; } }
int run3() { n3::W3 w; bool c = w < 3; return 0; }
namespace n4 { struct W4 { int a; }; inline namespace i4 { bool operator<(W4 a, int *b) { return 1; } } }
using namespace n4;
int run4() { W4 w; bool c = w < 3; return 0; }
namespace n5 { struct W5 { int a; }; bool operator<(W5 a, int *b) { return 1; } struct D5 : W5 { }; bool operator<(D5 a, char *b) { return 1; } }
namespace m5 { struct E5 : n5::W5 { }; bool operator<(E5 a, char *b) { return 1; } bool operator<(int, int *); }
int run5() { m5::E5 w; n5::D5 d; bool c = w < 3; bool e = d < 3; return 0; }
struct V6 { int k; template <class T> friend bool operator==(V6 a, T *b) { return 1; } friend bool operator==(V6 a, int *b) { return 1; } int m() { return 1; } };
struct U6 { int k; template <class T> friend bool operator==(U6 a, T *b) { return 1; } friend bool operator==(U6 a, int *b) { return 1; } int m() { return 1; } };
int run6() { V6 v; U6 u; bool a = v == 3; bool b = u == 3; bool c = u == v; return 0; }
int main() { return 0; }
