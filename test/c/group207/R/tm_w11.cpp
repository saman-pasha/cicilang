extern "C" int printf(const char *, ...);
struct U1{ int n1; int a1; }; template<class A1> struct L1{ A1 v1; L1(const A1& x1):v1(x1){} };
int go1(){ L1<int U1::*> h1(&U1::n1); return 0; }
int main() { return 0; }
