extern "C" int printf(const char *, ...);
struct X { int v; X *operator->*(int k) { v += k; return this; } }; int main() { X x{4}; x->*3; printf("%d\n", x.v); return 0; }
