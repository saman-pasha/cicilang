// a block's function declared again with another result alone
struct V { int v; };
void k(void) { int m(int); { long m(int); } int m(int); int m(long); }
void w(void) { int p(int); float p(int); V q(int, char *); int *q(int, char *); 
  auto l = [](void) { int p(char); void p(char); return 0; }; l(); }
void x(void) { long p(short); typedef int I; I r(I); int r(int); int r(const int); short r(const int); long r(int, int = 3); }
struct M { void f(void) { int a(int); char a(int); } };
int z1(int); int z2(int); struct S1 { int a; }; S1 z3(void); typedef S1 S2;
void y1(void) { float z1(int); int z2(int); S2 z3(void); int z4(char); int z4(int); }
float z4(char); float z2(char);
namespace n1 { float z1(int); void y2(void) { int z1(int); int z5(int); } }
namespace n2 { void y3(void) { char z5(int); } template<class T> T z5(int); template<class T> void y4(void) { } }
