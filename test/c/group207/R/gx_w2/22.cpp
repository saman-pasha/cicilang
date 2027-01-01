namespace a { int f(int x); 
int f(char *); }
int f(float); 
namespace b { using namespace a; int k; }
namespace d { 
int g() { using namespace b; f("a", 1); f; int (*p)(char) = f; return 0; } } int main() { }
