extern "C" int printf(const char *, ...);
template <class T> int h(T);
template <> int h<int>(int x);
int main() { printf("%d %d\n", h(5), h(6L)); return 0; }
template <> int h<int>(int x) { return x * 3; }
template <class T> int h(T x) { return (int)x + 1000; }
