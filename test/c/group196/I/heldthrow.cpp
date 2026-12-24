#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct q1 { vector<int> v; int k; q1() { k = 1; } ~q1() { printf("~q1 %zu\n", len(v)); } };
struct q2 { int u; q2(int x) { if (x > 5) throw x; u = x; } };
struct w { q1 a; q1 b; q2 c; vector<int> d; w(int x) : c(x) { push(a.v, x); if (x == 3) throw 33; push(d, 1); } };
struct w2 : q1 { q2 c; vector<int> d; w2(int x) : c(x), d([1, 2]) { push(v, x); push(v, x); if (x == 3) throw 34; } };
int main() { for (int i = 2; i < 8; i += (i == 2 ? 1 : 4)) { try { w x(i); printf("made %d\n", i); } catch (int e) { printf("caught %d\n", e); } try { w2 y(i); printf("made %d\n", i); } catch (int e) { printf("caught %d\n", e); } } return 0; }
