struct S { int v; };
struct U { S s; operator S() const { return s; } };
struct F { U u() { return U{{5}}; } };
int main() {
    F f;
    S &r = f.u();
    return r.v;
}
