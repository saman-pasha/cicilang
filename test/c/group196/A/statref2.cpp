#include <cstdio>
static int g = 5; static int arr[3] = {1, 2, 3};
struct S { static constexpr const int &r = g; static inline int &s = g; static constexpr int (&a)[3] = arr; static inline const int &t = 7; static int &o; static const char (&lit)[3]; };
int &S::o = g; const char (&S::lit)[3] = "op";
int main() { S::s = 8; S::a[1] = 9; printf("%d %d %d %zu %d %d %s\n", S::r, g, arr[1], sizeof S::a, S::t, S::o, S::lit); }
