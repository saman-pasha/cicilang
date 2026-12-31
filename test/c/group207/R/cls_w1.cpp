extern "C" int printf(const char *, ...);
int go1() { int x1 = 0; int *p1 = &x1; int a1 = p1->zz1; p1->zz1 = 3; return p1->zz1(); }
template <class T2> int f2(T2 *p2) { return p2->zz2; }
int go2() { int x2 = 0; return f2(&x2); }
void g3(void *p3) { p3->a3 = 1; } int go3() { int *q3[2]; q3->a3 = 1; (*q3)->b3 = 2; }
struct A4 { ~A4() {} ~A4() {} };
template <class T5> struct A5 { ~A5() requires (sizeof(T5) == 4) {} ~A5() requires (sizeof(T5) == 4) {} };
struct A6 { int &r6; }; struct B6 : A6 { using A6::A6; B6(char *); int k6 = 3; };
B6 b6;
int go6() {
  B6 c6; }
struct A7 { A7(int); }; struct B7 : A7 { using A7::A7; B7(char *); int k7 = 3; }; B7 b7;
struct A8 {}; struct B8 : A8 { using A8::A8; B8(char *); const int k8; };
int go8() {
  B8 c8; }
struct S9 { int a9; }; struct Fn9 { operator long S9::*() const; operator int() const; }; int g9(int S9::*);
int go9() { Fn9 n9; int S9::*m9 = n9; return g9(n9); }
struct S10 { int a10; }; struct Fn10 { }; int g10(int S10::*);
int go10() { Fn10 n10; int S10::*m10 = n10; return g10(n10); }
int main() { return 0; }
