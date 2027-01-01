namespace a { int f(int x); 
int f(char *); }
namespace b { int f(double x);
int f(long); }
int f(float); 
int main() { { using b::f; } using a::f; { using b::f; f("a", 1); f; int (*p)(char) = f; } return 0; }
