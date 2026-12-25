struct S { int k; explicit operator int() const { return k; } };
struct O { int k; };
struct R { int k; operator int() const { return k; } };
struct M { long l; int i; int j; M(S s, O o) : l(s), i(o), j{o} {} };
struct K { int i = S{1}; int j = O{2}; int h{O{3}}; };
int main() { S s{3}; O o{1}; long a = static_cast<long>(s); long b = (long)s; long c = long(s); int d(o); int *p = new int(o); long *q = new long(s); bool e(s); double f{s}; int g{o}; return 0; }
