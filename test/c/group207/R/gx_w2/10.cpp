int f(int x); int f(char *);
int main() { f("a", 1); f; int (*p)(char) = f; return 0; }
