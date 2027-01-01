struct S { int v; S make() const { return S{v + 1}; } };
S &f(S &s) {
    return s.make();
}
int main() { S s{1}; return f(s).v; }
