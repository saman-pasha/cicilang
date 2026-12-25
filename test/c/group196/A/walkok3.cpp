// ... a cast after an operator `>' in C++, and a qualified type before a declarator (1.6.218)
typedef int T;
struct S { struct U { int a; }; static int q; };
int f1(int q, int h) { int k = (int)(q > (T)h); return k }
int f2(S::U *u) { S::U *p = u }
int f3() { return S::q > (T)3 }
template <class X> int g(int x) { return x; }
int f4() { return g<int>(1) }
int main() { return f1(1, 2) }
int f5(int v) { decltype(v) f = decltype(v){7}; auto k = [](int x) -> decltype(x) { return x; }; return f + k(1) }
int f6(int v) { if (v) return 1; else return 0 ]; }
