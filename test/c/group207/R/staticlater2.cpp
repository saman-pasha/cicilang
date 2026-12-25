// ... and those with one, by brackets too.
template <class T> struct R { static T k[]; static int a[2]; static T b[2]; }; template <class T> T R<T>::b[2] = {1, 2}; template <class T> int R<T>::a[2] = {3, 4}; template <class T> T R<T>::k[] = {1, 2};
struct S { static int c[2] = {1, 2}; static int d[2][2]{{1}}; static int e = 4; static int f[2]; };
template <class T> struct U { static T g[2] = {1, 2}; };
int main() { return R<int>::k[0] + R<int>::a[1] + R<int>::b[1] + U<int>::g[0]; }
