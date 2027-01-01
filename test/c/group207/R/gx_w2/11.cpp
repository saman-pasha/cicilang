int f(int x);
int f(char *);
int f(long);
int f(int x) { return x; }
int main() { f("a", 1); f; int (*p)(char) = f; return 0; }
