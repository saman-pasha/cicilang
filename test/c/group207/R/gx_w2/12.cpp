int f(int x);
int f(char *, int, int);
int f(long);
int f(int, int, long);
int main() { f("a", 1); f; int (*p)(char) = f; return 0; }
