// a lambda's writes of const places through what it captured, and a body whose first return's value has no type
struct S { int a; const int c; };
const int ci = 1;
int f1(S *s) { auto l = [=]() mutable { s->c = 4; }; l(); return 0; }
int f2(S *s) { auto l = [=]() mutable { return s->c = 4; }; return l(); }
int f4(S &s) { auto l = [&]() { return s.c = 4; }; return l(); }
int f5() { const int k = 1; auto l = [&]() { k = 3; return 0; }; return l(); }
int f6(const S &s) { auto l = [&]() { return s.a = 4; }; return l(); }
int f7(int p) { auto l = [=]() { return p = 4; }; return l(); }
int f8(int p) { auto l = [=]() { p++; return 1; }; return l(); }
int f9(S *s) { auto l = [=] { return nosuch; }; auto m = [&] { return s->zz + 1; }; return l() + m(); }
