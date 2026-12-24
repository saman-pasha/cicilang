typedef struct { int a; int f() { return a; } } T1;
typedef struct
{
  int a = 3;
  int b;
}
T2;
struct B { int b; };
typedef struct : B { int a; } T3;
typedef struct { int a; static int s(); } T4;
typedef struct { int a; typedef int I; } T5;
typedef struct { int a; struct N { int f(); } n; } T6;
typedef struct { int a; struct N { int f; } n; } T7;
typedef struct { int a; friend void g(); } T9;
typedef struct { int a; static_assert(true, ""); using J = int; } T10;
typedef class { public: int a; } T11;
typedef union { int a; int f(); } T12;
typedef struct { int f(); } *T13;
typedef struct { int f(); } T14, T15;
typedef struct { private: int a; } T18;
typedef struct { struct { int f() { return 1; } } q; } T20;
struct C { typedef struct { int a; int f() { return a; } } T; };
void h() { typedef struct { int a; int f() { return a; } } L; }
using U = struct { int f(); };
typedef const struct { int f(); } T21;
int main() { }
