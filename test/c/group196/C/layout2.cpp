/* cicilang 1.6.214: ... of bases, accesses, templates' instances, closures and enumerations */
extern "C" int printf(const char *, ...);
struct N { int a; }; struct A : private N { }; struct B { B() = default; int x; }; class C { int a, b; }; class D { public: int a; };
struct F { int a; int : 3; }; struct G : N { int : 3; }; template<class T> struct H { T t; int k; private: T u; }; template<class T> struct I { T t; T u; };
struct J { struct { int p; }; int q; }; struct K { virtual ~K() = default; int a; }; struct L { static int s; int z = 3; }; struct M { int arr[]; }; struct O { N n; N m; }; struct P : N { using N::N; };
struct Q { int f() const { return 1; } private: void g(); static int s; }; struct R { B b; ~R() {} }; enum S { s1 }; enum class T1 : char { t }; union U1 { int a; private: int b; }; struct V { N *n; int V::*p; int (*f)(int); };
#define T(x) printf("%s %d %d %d %d %d\n", #x, __is_standard_layout(x), __is_trivial(x), __is_pod(x), __is_trivially_copyable(x), __is_aggregate(x))
int main() { T(A); T(B); T(C); T(D); T(F); T(G); T(H<int>); T(I<double>); T(I<B>); T(J); T(K); T(L); T(O); T(P); T(Q); T(R); T(S); T(T1); T(U1); T(V); auto lam = [](int a) { return a; }; T(decltype(lam)); T(int[2][3]); T(H<N>[4]); return 0; }
