#include <vector>
extern "C" int printf(const char *, ...);
template<class T1> using Fn1=void(T1); template<class T1, class R1=T1> using Fr1=R1(T1,int); int n1 = 0;
void d1(int x1){ n1 += x1; } int e1(int a1,int b1){return a1+b1;}
int go1(){ Fn1<int>* p1=d1; p1(3); Fr1<int>* q1=e1; return n1 * 10 + q1(1,2); }
struct A2 { int k2; }; using F1_2 = int(A2); using F2_2 = A2(int, A2 &); using F3_2 = void(); typedef int F4_2(A2); using F5_2 = int (*)(A2); template <class T2> using F6_2 = T2 (&)(T2, T2 *); template <class T2> using F7_2 = T2(T2); template <class... T2> using F8_2 = int(T2...); int f2(A2 a2) { return a2.k2; } A2 g2(int a2, A2 &b2) { return {a2 + b2.k2}; } int h2(int, int *) { return 7; } int k2(int a2) { return a2; } int m2(int a2, char b2) { return a2 + b2; }
int go2() { F1_2 *a2 = f2; F2_2 *b2 = g2; F4_2 *c2 = f2; F5_2 d2 = f2; A2 x2{3}; F6_2<int> r2 = h2; F7_2<int> *s2 = k2; F8_2<int, char> *t2 = m2; return a2(x2) + b2(1, x2).k2 * 10 + c2(x2) + d2(x2) + r2(1, nullptr) + s2(5) + t2(1, 'a') - 90; }
template<class T3> struct G3{ T3 v3; };
template<class T3> int f3(const G3<T3>&, const G3<T3>&){ return 1; } template<class T3, class S3> int f3(S3, G3<T3>){ return 2; }
template<class T3> int g3(G3<T3>){ return 1; } template<class S3> int g3(const S3 &){ return 2; }
template<class T3> int h3(const G3<T3> &){ return 1; } template<class S3> int h3(S3){ return 2; }
template<class T3> int k3(G3<T3 *>){ return 1; } template<class S3> int k3(G3<S3>){ return 2; }
template<class T3> int m3(const G3<T3 *> &){ return 1; } template<class S3> int m3(G3<S3>){ return 2; }
int go3(){ G3<int> x3{3}; G3<int *> y3{nullptr}; return f3(x3,x3) + f3(3,x3) * 3 + g3(x3) * 10 + h3(x3) * 20 + k3(y3) * 40 + m3(y3) * 80; }
struct A4 { int k4; A4(int k4) : k4(k4) { } operator int() const { return k4; } }; typedef int I4; int n4 = 3;
template <class T4> struct R4 { static const int v4 = 1; }; template <class T4> struct R4<int(T4)> { static const int v4 = 2; }; template <class T4> struct R4<T4(T4)> { static const int v4 = 3; };
int go4() { int x4 = 4; std::vector<int> q4{1, 2}; int a4 = (int)(x4) + int(x4) + (I4)(x4) + I4(x4) + (A4(x4)) + sizeof(I4(x4)) + (std::vector<int>(q4)).size(); return a4 + R4<int(A4)>::v4 * 10 + R4<A4(A4)>::v4 + sizeof(int(n4)) + alignof(I4); }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
}
