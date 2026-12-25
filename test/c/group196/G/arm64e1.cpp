struct B { virtual int f() { return 1; } int x; };
int g(B *b) { return b->f(); }
B b;
int main() { return g(&b); }
