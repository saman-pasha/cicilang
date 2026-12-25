// arrays by reference in the partial ordering ([temp.deduct.partial]/9, [temp.deduct.type]/8; 1.6.214)
extern "C" int printf(const char *, ...);
template <class T, int N> int e(const T (&)[N]) { return 3; } template <class T, int N> int e(T (&)[N]) { return 4; } template <class T> int q(const T &) { return 1; } template <class T> int q(T &) { return 2; }
int main() { int ar[2] = {}; const int car[2] = {}; const int c = 1; int m = 2; printf("%d%d%d%d\n", e(ar), e(car), q(c), q(m)); }
template <class T, int N> int w(T (&)[N]) { return 1; } template <class T> int w(T &) { return 2; } template <class T, int N> int y(T (&&)[N]) { return 1; } template <class T, int N, int M> int y(T (&)[N][M]) { return 2; } template <class T, int N> int y(T (&)[N]) { return 3; } int z2() { int a[2], b[2][3]; return w(a) * 100 + y(a) * 10 + y(b); }
static int zz = printf("%d\n", z2());
