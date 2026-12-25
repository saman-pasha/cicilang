extern "C" int printf(const char *, ...);
namespace g { struct P { int v; }; int con(P, double) { return 1; } int one(P, long) { return 3; } }
template <class T> int con(T, int) { return 2; }
template <class T> int one(T, T) { return 4; }
int main() { g::P p{3}; printf("%d %d %d\n", con(p, 1), con(p, 1.5), one(p, 1)); }
