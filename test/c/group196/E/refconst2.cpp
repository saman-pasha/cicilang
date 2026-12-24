struct S { int a; }; namespace n { const S arr[2] = {{1}, {2}}; const S *p = arr; S o{5}; const S &cr = o; S &nr = o; }
S &g1() { return const_cast<S &>(n::arr[0]); }
S &g2() { return n::o; } S &g3() { return n::nr; } const S &g4() { return n::arr[1]; } const S &g5() { return *n::p; } const S &g6() { return n::cr; }
struct V { V() : v(3) {} int v; }; const V kv; V &gv() { return const_cast<V &>(kv); }
int main() { S &a = n::nr; const S &b = n::cr; S &c = const_cast<S &>(n::cr); return g1().a + g2().a + g3().a + g4().a + g5().a + g6().a + a.a + b.a + c.a + gv().v; }
