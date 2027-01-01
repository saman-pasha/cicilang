namespace a { struct A { }; int f(A, int, int x); 
int f(A); }
namespace b { int f(double x);
int f(a::A, int, int, int); }
using b::f;
int main() { f(a::A(), 1); f(1, 2); return 0; }
