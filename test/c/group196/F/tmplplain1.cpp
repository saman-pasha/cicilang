#include <cstdio>
struct U { int v[3]; }; struct M { int k; }; struct K { int z; };
template <int I> int &get(U &u) { return u.v[I]; }
template <int I> const int &get(const U &u) { return u.v[I]; }
template <int I> int &&get(U &&u) { return static_cast<int &&>(u.v[I]); }
template <int I> K get(const M &m) { return K{m.k + I}; }
template <int I> long f(U *u) { return 1; }
template <int I> char f(M *u) { return 2; }
template <int I> long g(U u) { return 1; }
template <int I> char g(M u) { return 2; }
int main() { M m{5}; printf("%d %d %d\n", get<1>(static_cast<M &&>(m)).z, get<2>(m).z, get<0>(M{9}).z); printf("%d %d\n", (int)f<0>(&m), (int)g<0>(m)); }
