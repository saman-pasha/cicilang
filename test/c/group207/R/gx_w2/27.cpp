template <class T> int f(T *, T, T);
int f(int x);
template <class T> int f(T);
int f(char *);
int main() { int (*p)(char, int) = f; return 0; }
