namespace c { int f(int x);
int f(char *);
int f(long);
int g() { f("a", 1); f; int (*p)(char) = f; return 0; } } int main() { }
