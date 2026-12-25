// 1.6.214: an enumerator is an rvalue of its enumeration, by its typedef's first name; a second name's (aka ...)
typedef enum { a0, a1 } X, Y;
typedef enum { b0 } *PX, Z;
namespace n { typedef enum { d0, d1 } D, E; }
int *p1 = a1;
int *p2 = b0;
int *p4 = n::d1;
int f() {
  typedef enum { p0, p1 } BX, BY;
  Y y = p0;
  Z z = a0;
  return 0;
}
struct S { typedef enum { m0, m1 } M, K; int g() { int *r = m1; return 0; } };
template <class T> int h(T) { T t = 3; return t; }
int k = h(a0);
