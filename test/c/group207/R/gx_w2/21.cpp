namespace a { int f(int x); 
int f(char *); }
namespace b { using namespace a; int k; }
namespace d { int f(float); 
int f(short);
int g() { using namespace b; f("a", 1); f; int (*p)(char) = f; return 0; } } int main() { }
