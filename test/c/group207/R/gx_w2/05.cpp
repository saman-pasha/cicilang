namespace a { int f(int x); int f(char *); }
namespace b { int f(double x); int f(long); }
int main() { using a::f; using b::f; int (*p)(char) = f; return 0; }
