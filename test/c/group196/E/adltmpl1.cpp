extern "C" int printf(const char *, ...);
namespace g { struct P { int v; }; template <class T> int gen(T) { return 1; } template <class T> int two(T, int) { return 5; } } template <class T> int gen(T *) { return 2; } template <class T> int two(T *, int) { return 6; } struct Q {}; template <class T> int gen3(T *) { return 7; } namespace g { int gen3(P) { return 8; } }
int main() { g::P p{3}; printf("%d %d %d %d %d\n", gen(p), two(p, 1), gen3(p), gen3(&p), two((Q *)0, 2)); }
