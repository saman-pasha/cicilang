struct A { struct { int a; int a; int b; }; int b; int a; };
struct B { struct { struct { int q; int q; }; int b; }; int b; int q; };
struct C { union { int x; struct { int x; int w; }; int v; }; int w; int v; };
struct D { int a, b, a; };
struct E { int b; struct { int a, b; } ; };
struct G { union { struct { int m; }; struct { int m; }; int n; }; int n; int m; };
struct H { int a; struct { int a; int c; }; int c; };
struct I { int a; struct { int b; } a; };
struct J { struct { int b; int c; } a; int a; int b; };
struct D2 {
  int a, b,
    a;
  int (*f)(int a), a;
};
struct K { struct { struct { int k; int j; } n; int k; }; int k; struct { int m : 3, : 2, n; }; };
struct L { enum { X1, X2 } x; struct { int x; int : 0; }; struct T { int x; } y, *y; };
struct P2 { struct { struct { int q; }; int b; void f(); }; int b; };
struct Q2 { union { struct { int q; }; int b; }; int c; int q; };
struct W { struct { int a; }; struct { int b; }; int c; };
