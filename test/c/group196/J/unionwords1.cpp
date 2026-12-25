union U { int a; int &b; };
union V { int a; virtual void f();
  virtual ~V();
  virtual int g() { return a; } };
struct A { }; struct A2 { };
union W : A { int b; };
union W2 : private A2 { int b; };
typedef int &R;
union X { R r; int &&q; int f(int &z) { struct L { int &k; virtual void m(); }; return z; } static int &s; struct In { int &z; virtual void f(); }; int *p; };
struct S { union { int a; int &b; }; union { int &c; } d; union N { int &e; } f; int &ok; };
template <class T> union Y { T t; T &u; int &v; };
void f() { union L { int &a; } ; union { int b; int &c; } v; }
union Ok { int a; float f; int g() { return a; } Ok() : a(1) {} ~Ok() {} static int s; };
union W3 : A { int b; int &c; } w3;
struct B : union U { int a; };
struct B2 : int { int a; };
struct B3 : struct A { int a; };
struct B4 : A, enum E { int a; };
struct B5 : public 3 { int a; };
