struct P { int a, b; };
int f(const int *p) { return *p; }
int g() { return (static int){7} + 1; }
int h() { return f(&(static const int){ 7 }); }
int k() { const P &r = (static P){1, 2}; return r.a; }
int m() { return (register int){7}; }
int main() { return g() + h() + k() + m(); }
