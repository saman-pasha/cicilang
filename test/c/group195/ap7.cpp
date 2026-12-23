namespace n { int x[2] = { 1, 2 }; }
struct S { int f() { for (int & x : n::x) x++; } };
int main() { }
