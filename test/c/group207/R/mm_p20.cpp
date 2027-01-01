struct B { int a; }; struct S : B { int b; };
S v = {{1}, 2};
S w = {1, 2};
S x[] = {{{1}, 2}, {{3}, 4}};
S y[2] = {{1, 2}, {3, 4}};
int main() { S z[] = {{{1}, 2}, {3, 4}}; S q[2] = {{1, 2}, {3, 4}}; return v.a + w.a + v.b + w.b - 6 + x[1].a - 3 + y[1].b - 4 + z[1].a - 3 + q[1].b - 4 + sizeof(z) / sizeof(S) - 2; }
