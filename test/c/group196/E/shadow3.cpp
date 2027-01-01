// the mix
extern "C" int printf(const char *, ...);
namespace n { struct S { int m; int g() { return m; } }; S s = {5}; S mk() { return S{8}; } int arr[2] = {3, 4}; const char *t = "z"; }
int main() { char s = 'a'; int arr = 1, t = 2; double S = 1; auto o = n::s; auto &r = n::s; r.m = 6; auto a = n::arr; auto u = n::t; auto *q = &n::s; n::S w = n::mk(); printf("%d %d %d %s %d %d %c%d%d%g\n", o.g(), r.m, a[1], u, q->m, w.g(), s, arr, t, S); }
