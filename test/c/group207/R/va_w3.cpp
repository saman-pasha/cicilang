struct C { operator int() const { return 1; } }; struct F { int w; 
F(long) : w(1) {}
 F(...) : w(3) {} }; int main() {
 C c; 
F f(c); return f.w; }
