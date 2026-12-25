struct S4 { int q() { return 1; } int f() { struct A { int c() { return q(); } }; return A{}.c(); } }; 
int main() { S4 s; return s.f(); }
