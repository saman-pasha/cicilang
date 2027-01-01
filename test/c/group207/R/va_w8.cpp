struct S { int v; S(char) : v(1) {} };
struct F { int w;
 F(const S &) : w(1) {}
 F(...) : w(3) {}
 F(const F &) : w(4) {}
 };
int main() {
 F f('c');
 return f.w; }
