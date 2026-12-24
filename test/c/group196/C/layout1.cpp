/* cicilang 1.6.214: the traits of a type's layout: standard, trivial, pod, trivially copyable, aggregate */
extern "C" int printf(const char *, ...);
struct A { A(); int x; ~A(); }; struct B { int a; private: int b; }; struct C { virtual void f(); }; struct D : A { }; struct E : A { int y; }; struct F { int &r; };
struct G { A a; }; struct M {}; struct H : M { M m; }; struct I : M { int z; }; struct J : virtual M { }; struct K { B b; }; struct L { protected: int a; int b; }; union U { int a; A *p; };
struct N { int a; }; struct O : N { static int s; void g(); }; struct P : N, M { }; struct Q : M { union { M m; int i; }; }; struct R : M { M m[2]; }; struct S2 { int a; public: int b; };
#define T(x) printf("%s %d %d %d %d %d\n", #x, __is_standard_layout(x), __is_trivial(x), __is_pod(x), __is_trivially_copyable(x), __is_aggregate(x))
int main() { T(A); T(B); T(C); T(D); T(E); T(F); T(G); T(H); T(I); T(J); T(K); T(L); T(U); T(O); T(P); T(Q); T(R); T(S2); T(int); T(int[3]); T(A[2]); T(int &); T(void); T(M); T(const A); T(A *); T(int A::*); void more(); more(); return 0; }
struct W1 { W1() = delete; int a; }; struct W2 { W2(int); int a; }; struct W3 { const int c; }; struct W4 { W4(); W4(const W4 &) = default; int a; };
void more() { T(W1); T(W2); T(W3); T(W4); }
