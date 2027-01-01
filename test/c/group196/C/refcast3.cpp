struct P { int v; };
int *f() { P l{1}; return &static_cast<P &>(l).v; }
int main() { return *f(); }
