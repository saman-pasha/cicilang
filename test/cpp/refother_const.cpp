struct S { int v; S() : v(0) {} };
struct T { int w; };
int main() { T t{1}; const S &r = t; return r.v; }
