struct K { int f(int); void run(); }; namespace a { struct S {}; int f(S); }
void K::run() { using ::a::f;
f(1); }
