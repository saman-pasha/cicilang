extern "C" int printf(const char *, ...);
extern int w[]; int w[] = {1, 2, 3}; template <class T, int N> int len(T (&)[N]) { return N; } struct H { static int k[]; static const char *n[]; }; int H::k[] = {4, 5}; const char *H::n[] = {"a", "b", "c", "d"};
int main() { int s = 0; for (int x : w) s += x; for (int &x : H::k) s += x; for (const char *p : H::n) s += p[0] - 'a'; int b[sizeof(w) / sizeof(w[0])]; b[2] = 1; printf("%d %d %d %d %d\n", s, len(w), len(H::k), len(H::n), (int)sizeof b + b[2]); }
