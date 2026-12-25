extern "C" int printf(const char *, ...);
template <class T> int h(T);
template <> int h<int>(int x);
template <class T> int k2(T t);
template <> int k2(int x) { return 1; }
template <class T> int k2(T t) { return 2; }
int main() { printf("%d %d\n", k2(1), k2(1L)); printf("%d %d\n", h(5), h(6L)); return 0; }
template <> int h<int>(int x) { return x * 3; }
template <class T> int h(T x) { return (int)x + 1000; }
