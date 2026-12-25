struct B { int a; }; struct S : B { int b; };
S s[] = {1, 2, 3, 4};
S u[] = {{1, 2}, 3, 4};
S v[] = {{{1}, 2}, {3, 4}};
int main() { S w[] = {1, 2, 3}; return sizeof(s) / sizeof(S) + sizeof(u) / sizeof(S) * 10 + sizeof(v) / sizeof(S) * 20 + sizeof(w) / sizeof(S) * 40 + s[1].b + s[1].a - 7 - 142 + w[1].a - 3 + w[1].b; }
