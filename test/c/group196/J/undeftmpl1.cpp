// a class template that nothing defines, wherever an instance of it is asked complete (1.6.214)
struct I;
I *ip();
I ri();
template<class T> struct TF;
template<class T> struct TF;
TF<int> *fp();
TF<int> rf();
int f1() { fp()->x = 1; return 0; }
int f2() { ip()->x = 1; return 0; }
int f3() { ri(); return 0; }
int f4() { rf(); return 0; }
int f5(TF<int> &r) { return r.x; }
int f6(TF<int> &r) { return r.m(); }
int f7(TF<int> *p) { p++; return 0; }
int f8() { new TF<int>; return 0; }
int g1() { return TF<int>::z; }
int g2() { TF<int>::m(); return 0; }
int g3() { TF<int>(); return 0; }
int g4() { try { } catch (TF<int> &) { } return 0; }
TF<int> t2[3];
extern TF<int> te;
namespace N { template<class T> class Q; Q<int> q1; }
N::Q<char> q2;
