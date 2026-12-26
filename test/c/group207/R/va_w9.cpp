struct S { int v; S(char) : v(1) {} };
struct H { H(int *) {}
 H(...) {} };
int f(const H &) { return 1; }
int f(const S &) { return 2; }
int main() { return f('c'); }
