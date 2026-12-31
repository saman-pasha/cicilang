extern "C" int printf(const char *, ...);
struct S1 { S1(int); };
struct B1 { }; struct D1 : B1 { };
void f1(B1 b, char *p); void f1(int *q, int a); void f1(B1 b, S1 *s); void f1(long a, S1 *s); void f1(S1 a, S1 *s); void f1(double a, S1 *s); void f1(char a, B1 *s);
int run1() { D1 d; f1(d, 1); f1(1, 2); f1(2.5, d); f1('c', d); return 0; }
struct S2 { S2(int); }; struct T2 { operator int(); operator short(); };
void f2(int a, char *p); void f2(double q, char *a); void f2(S2 b, char *p); void f2(long b, char *p); void f2(short b, char *p); void f2(bool b, char *p); void f2(...); void f2(char *, int);
int run2() { short s = 1; T2 t; f2(s, 1, 2); f2(s, 1.5); f2(true, 1.5); f2(t, 2.5); return 0; }
struct S3 { S3(int); };
void f3(int a, int b, char *p); void f3(int q, S3 b, char *a); void f3(S3 b, int c, char *p); void f3(long b, int c, char *p); void f3(int b, long c, char *p); void f3(int a, char *, int b); void f3(char *, int, int); void f3(char *, int, long);
int run3() { short s = 1; f3(s, 1, 2); f3(1, 2, 3); f3(1, 1.5, 2); return 0; }
struct B4 { }; struct D4 : B4 { }; struct E4 : D4 { };
void f4(B4 &a, int *b); void f4(const B4 &a, int *b); void f4(D4 &a, int *b); void f4(const D4 &a, int *b); void f4(E4 &a, int *b); void f4(const E4 &a, int *b); void f4(E4 a, int *b); void f4(E4 &&a, int *b);
int run4() { E4 e; const E4 c; D4 d; f4(e, 1); f4(c, 1); f4(d, 1); f4(E4(), 1); return 0; }
struct B5 { }; struct D5 : B5 { };
void f5(B5 *a, int *b); void f5(const B5 *a, int *b); void f5(D5 *a, int *b); void f5(const D5 *a, int *b); void f5(void *a, int *b); void f5(const void *a, int *b); void f5(bool a, int *b); void f5(int a, int *b);
int run5() { D5 d; const D5 c; f5(&d, 1); f5(&c, 1); f5(0, 1); f5(nullptr, 1); return 0; }
enum E6 { e16 }; enum class F6 { f1 };
void f6(int a, int *b); void f6(E6 a, int *b); void f6(unsigned a, int *b); void f6(long a, int *b); void f6(F6 a, int *b); void f6(char a, int *b); void f6(const int &a, int *b); void f6(int &a, int *b);
int run6() { E6 e = e16; F6 g = F6::f1; int i = 0; const int ci = 0; char c = 'a'; f6(e, 1); f6(g, 1); f6(i, 1); f6(ci, 1); f6(c, 1); f6(3L, 1); return 0; }
struct V7 { template <class T> V7(T); }; struct W7 { operator bool() const; };
void f7(int a, int *b, int c); void f7(V7 a, int *b, long c); void f7(W7 a, int *b, int c); void f7(bool a, int *b, int c); void f7(double a, int *b, int c); void f7(const char *a, int *b, int c); void f7(char *a, int *b, int c);
int run7() { W7 w; char k[4]; f7(w, 1, 2); f7("a", 1, 2); f7(k, 1, 2); f7(2.5f, 1, 2L); return 0; }
int main() { return 0; }
