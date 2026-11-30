namespace N { int f(int x) { return x; } }
using N::f;
int f(int &x) { return x + 1; }
int main() { int a = 1; return f(a); }
