extern "C" int printf(const char *, ...);
namespace n1 { struct W1 { int a; }; bool operator<(W1 a, int *b) { return 1; } }
using namespace n1;
int go1() { W1 w; bool c = w < 3; return 0; }
namespace n2 { struct W2 { int a; }; bool operator<(W2 a, int *b) { return 1; } }
int go2() { using namespace n2; W2 w; bool c = w < 3; n2::W2 v; bool d = v < 3; return 0; }
namespace n3 { struct W3 { int a; }; bool operator<(W3 a, int *b) { return 1; } }
using n3::W3;
int go3() { W3 w; bool c = w < 3; n3::W3 v; bool d = v < 3; int e = w; return 0; }
namespace n4 { struct W4 { int a; }; namespace m4 { struct K4 { int a; K4(int); }; } }
using n4::W4; using namespace n4::m4;
struct Q4 { W4 w; K4 *k; W4 f(); };
int go4() { W4 w; K4 k(1); Q4 q; w < 1; k < 1; q.w < 1; q.k < 1.5; q.f() < 1; const W4 &r = w; r < 1; for (W4 &z : { w }) { } return 0; }
namespace n5 { struct W5 { int a; }; int g(int); }
int go5() { using n5::W5; W5 w; w < 1; { using namespace n5; W5 v; v < 1; int k = v; } return 0; }
int f5(n5::W5 w) { return w; }
int main() { return 0; }
