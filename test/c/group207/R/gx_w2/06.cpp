namespace a { int f(int x); int f(char *); }
namespace b { int f(double x); int f(long); }
int main() { using b::f; using a::f; int (*p)(char) = f; f("a", 1); f; return 0; }
