extern "C" int printf(const char *, ...);
int two() { return 2; }
struct P { int x, y; }; template <class T> struct R { static P ps[2]; static P one; static int v[3]; static int k[]; static inline P q = {two(), 1}; static inline int w[2] = {two(), 5}; }; template <class T> P R<T>::ps[2] = {{1, 2}, {3, two()}}; template <class T> P R<T>::one = {4, two()};
template <class T> int R<T>::v[3] = {1, two(), sizeof(T)}; template <class T> int R<T>::k[] = {1, 2, 3, 4};
int main() { printf("%d %d %d %d %d\n", R<int>::ps[1].y, R<int>::one.y, R<char>::v[1] + R<char>::v[2], R<int>::q.x, R<int>::w[0]); printf("%d\n", R<int>::k[3]); }
