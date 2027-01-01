// of arrays, pointers and objects
extern "C" int printf(const char *, ...);
namespace n { struct S { int m; }; S s = {5}; int arr[2] = {3, 4}; const char *t = "z"; double d = 1.5; }
int main() { int arr = 1, t = 2; char d = 'c'; auto a = n::arr; auto u = n::t; auto v = n::d; printf("%d %s %g %d%d%c\n", a[1], u, v, arr, t, d); }
