#include <cstdio>
static int g = 5; 
int two() { return 2; }
struct S { static constexpr const int &r = g; static inline int &s = g; static inline const int &t = 7; static int &o; static inline const int &u = two(); static inline int &&v = two(); };
int &S::o = g; 
int main() { S::s = 8; printf("%d %d %d %d %d %d\n", S::r, g, S::t, S::o, S::u, S::v); }
