struct B { int k; B(int x) : k(x) {} B(const B &o) : k(o.k + 10) { } ~B() { } }; struct H { B b[2]; B c; int i[2]; H() : b{1, 2}, c(3), i{4, 5} {} H &self() { return *this; } H *ptr() { return this; } };
H &fh(H &h) { return h; }
int main() { H h; auto &r = h.self().b; B (&r2)[2] = h.self().b; B &c = h.self().c; int (&i)[2] = h.self().i; auto &j = fh(h).i; B (&q)[2] = h.ptr()->b; B (&t)[2] = fh(h).b; return r[1].k + r2[0].k + c.k + i[0] + j[1] + q[0].k + t[1].k; }
