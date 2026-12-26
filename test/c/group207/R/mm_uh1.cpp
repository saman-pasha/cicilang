#include <cstdio>
struct P { int r(int *, int) { return 1; } }; struct Q { int w(const char *, int) { return 2; } template <class T> int t(T) { return (int)sizeof(T); } }; struct R : P, Q { };
struct bs : R { using R::w; using R::t; virtual int w(P &, int) { return 3; } virtual int w(const char *, int, int) { return 4; } int t(int, int) { return 0; } };
template <class T> struct V { int k; }; template <class T> struct VP : virtual V<T> { int r(T *, int) { return 1; } }; template <class T> struct VQ : virtual V<T> { int w(const T *, int) { return 5; } }; template <class T> struct VR : VP<T>, VQ<T> { };
struct vs : VR<char> { using VR<char>::w; virtual int w(P &, int) { return 6; } };
int main() { bs b; P p; vs v; std::printf("%d %d %d %d %d %d\n", b.w("a", 2), b.w(p, 1), b.w("a", 1, 2), b.t('c'), v.w("x", 1), v.w(p, 1)); }
