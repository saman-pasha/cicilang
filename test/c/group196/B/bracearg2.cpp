// a list for a scalar parameter that it initializes not (1.6.196)
void h(int) {}
void h1(int a, int b);
void h2(double);
struct P { int a; };
void h3(P);
struct S { void m(int); };
int main() { h({3}); h({}); h3({1}); h3({}); }
void w1() { h({{2}}); }
void w2() { h({1, 2}); }
void w3() { h1({1}, {{2}}); }
void w4() { S s; s.m({{2}}); s.m({3}); }
