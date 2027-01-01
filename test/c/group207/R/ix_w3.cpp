extern "C" int printf(const char *, ...);
int f1(int *) { return 3; } int f1(const int &) { return 3; } int go1() { return f1({}); }
struct P2 { int a2, b2; }; struct K2 { K2(P2 p2) : v2(p2.a2) { } K2(int a2, int b2) : v2(a2 + b2) { } int v2; }; int go2() { return K2({1, 2}).v2 - 1; }
struct S3 { template <class... T3> int m3(T3 &&...) const { return 1; } int m3(const bool &) { return 2; } }; int go3() { S3 s3; auto l3 = [] { }; return s3.m3(l3); }
struct B4 { int bm4 = 0; }; struct D4 : B4 { int dm4 = 0; }; int go4() { D4 d4{1.5}; return d4.bm4; }
struct B5 { int bm5 = 0; }; struct D5 : B5 { int dm5 = 0; }; int f5(const D5 &) { return 1; } int go5() { return f5({1.5}); }
struct B6 { int bm6 = 0; }; struct D6 { B6 b6; int dm6 = 0; }; int f6(const D6 &) { return 1; } int go6() { return f6({1.5}); }
struct G7 { explicit G7(...) : v7(99) { } G7(int) : v7(1) { } int v7; }; int rtake7(const G7 &q7) { return q7.v7; } int go7() { return rtake7({}); }
struct G8 { template <class T8> G8(T8) : v8(1) { } explicit G8(const char &&) : v8(3) { } int v8; }; int take8(G8 q8) { return q8.v8; } int rtake8(const G8 &q8) { return q8.v8; } int go8() { return take8({1.5}) - 1 + rtake8({1.5}) - 1 + take8({'a'}) * 0; }
template <class T9> int f9(T9, int = 0) { return 1; } template <class T9> int f9(T9) { return 2; } int go9() { return f9(1); }
struct S10 { template <class T10> int m10(T10, int = 0) { return 2; } template <class... T10> int m10(int, T10...) { return 3; } }; int go10() { S10 s10; return s10.m10(1) - 3 + s10.m10(1, 2); }
int main() { return 0; }
