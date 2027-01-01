struct S { int v; S make() const { return S{v + 1}; } S &self() { return *this; } };
int main() {
    S s{1};
    S &q = s.self();
    S &r = s.make();
    return r.v + q.v;
}
