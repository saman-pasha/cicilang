// A hidden friend beside a free function of its name, before and after its class (1.6.72): the friend joins the name's set,
// where `fr(h)' was refused `no matching function for call to 'fr''
#include <cstdio>
int gr(double d) { return (int)d + 200; }
struct H { int v; friend int fr(H h) { return h.v; } friend int gr(H h) { return h.v * 2; } };
int fr(double d) { return (int)d + 100; }
int main() { H h{5}; std::printf("%d %d %d %d\n", fr(h), fr(2.5), gr(h), gr(1.5)); return 0; }
