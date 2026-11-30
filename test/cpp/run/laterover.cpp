// Calls that an overload declared later would fit better (1.6.72): each calls the overload that it saw, as clang++ does -- a
// free function, a prototype before its definition, a hidden friend beside the free overloads of its name, a member's body,
// a namespace's function and a character for a long, where the later overload was called
#include <cstdio>
int later(double d) { return (int)d; }
int callf() { return later(1); }
int later(int x) { return x + 1; }
int proto(int);
int callp() { return proto(2); }
int proto(int x) { return x * 10; }
struct H { int v; friend int fr(H h) { return h.v; } };
int fr(double d) { return (int)d + 100; }
int callfr() { H h{5}; return fr(h) + fr(2.5); }
int fr(int k) { return k + 1000; }
int pick(double d) { return (int)d; }
struct M { int m() { return pick(3); } };
int pick(int k) { return k + 50; }
namespace ns { int q(double d) { return (int)d; } int callq() { return q(4); } int q(int k) { return k + 70; } }
long pick2(long v) { return v; }
long callpick2() { return pick2('a'); }
long pick2(char c) { return c + 1000; }
int main() { M m; std::printf("%d %d %d %d %d %ld %ld %d %d\n", callf(), callp(), callfr(), m.m(), ns::callq(), callpick2(), pick2('a'), pick(3), later(1)); return 0; }
