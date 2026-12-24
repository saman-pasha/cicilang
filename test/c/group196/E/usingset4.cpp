namespace a { int f(int) { return 1; } } namespace b { int f(double, int) { return 2; } } namespace c { int f(int) { return 3; } }
int m1() { using a::f; using b::f; return f("x"); }
int m2() { using a::f; using c::f; return f(1); }
int m3() { using a::f; using a::f; return f(1); }
int f(int);
int m4() { using a::f; using ::f; return f(2); }
int main() { return 0; }
