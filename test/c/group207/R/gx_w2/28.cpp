template <class T> int f(T *, T, T);
template <class T> int f(T);
int main() { f("a", 1); return 0; }
