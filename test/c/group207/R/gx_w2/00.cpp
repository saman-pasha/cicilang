namespace a { int f(int x); int f(char *); }
namespace b { int f(double x); int f(long); }
using a::f; using b::f; int main() { int (*p)(char) = f; return 0; }
