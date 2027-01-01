template <class T> int f(T *, T, T);
int f(int x);
template <class T> int f(T);
int f(char *);
int main() { f("a", 1); f; return 0; }
