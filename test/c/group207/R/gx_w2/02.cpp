namespace a { int f(int x); int f(char *); }
namespace b { int f(double x); int f(long); }
using b::f; using a::f; int f(float); int f(short); int main() { int (*p)(char) = f; return 0; }
