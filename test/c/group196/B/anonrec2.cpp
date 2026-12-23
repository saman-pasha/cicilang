struct A { struct { static void g(); int a; }; };
struct B { struct { struct N { int x; } n; }; };
struct D { union { static_assert(1, ""); struct M; int a; }; };
struct E { struct { template <class T> struct V { }; int a; }; };
struct F { struct { struct { int a; } n; int b; union { int c; float d; }; }; };
struct G { struct { static int s, t; typedef int T, U; int p, q(); }; };
struct I { class { int a; static int s; typedef int T; }; };
int main() { return 0; }
