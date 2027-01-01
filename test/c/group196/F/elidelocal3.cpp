struct S { long self; int k; S(int k) : self((long) this), k(k) {} S(const S &o) : self((long) this), k(o.k + 100) {} ~S() {} };
int f(int i) { S n = (0, S(16)); S m = (i++, S(17)); S o = (i, S(2)); return n.k + m.k + o.k; }
