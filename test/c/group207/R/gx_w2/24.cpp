namespace a { int f(int x); 
int f(char *); }
int f(int x); 
int f(float); 
int f(int x) { return x; }
int f(float, float, float);
int f(char *, char *, char *); int f(float, float, float);
int main() { f("a", 1); f; int (*p)(char) = f; return 0; }
