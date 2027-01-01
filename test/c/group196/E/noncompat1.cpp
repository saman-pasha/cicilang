struct B { int z; };
typedef struct { int a;
  int f() { return a; }
} T;
typedef struct { int a = 3; } U;
typedef struct { struct { int b; int g() { return b; } } in; } V;
typedef struct { int a; using X = int; } Y;
typedef struct : B { int a; } D1;
typedef struct { int a; struct In { int k; } i; enum { q } e; } OK;
typedef struct { int a; int f(); } *PT;
typedef struct Tagged { int a; int f() { return a; } } TT;
namespace n { typedef struct { int a; typedef int I; } M1; }
int g() { typedef struct { int a; int h() { return a; } } L; L l{2}; return l.h(); }
class C { typedef struct { int a; friend int g(); } F; };
int main() { return 0; }
