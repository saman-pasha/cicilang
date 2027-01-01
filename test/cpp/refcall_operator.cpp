struct S { int v; };
S operator+(const S &a, const S &b) { return S{a.v + b.v}; }
int main() {
    S a{1}, b{2};
    S &r = a + b;
    return r.v;
}
