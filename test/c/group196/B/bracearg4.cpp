// a list in a list, of a local, a global and a member function's argument (1.6.196)
int f() { return {{1}}; }
double g2() { return {{{2}}}; }
int main() { int x{{4}}; return x; }
int k() { int y = {{4}}; return y; }
struct S { void m(int); void n(double); };
void w4() { S s; s.m({{2}}); s.n({{2.5}}); }
int gg{{7}};
int hh = {{{7}}};
