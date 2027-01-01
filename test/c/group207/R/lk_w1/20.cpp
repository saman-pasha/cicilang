namespace a { struct S {}; int f(S); }
struct K { int f(int); void run() { using ::a::f;
f(1); } };
