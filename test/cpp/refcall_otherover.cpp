struct S { int v; };
struct T { int w; operator S() const { return S{w}; } };
S gs{7};
S &pick(int) { return gs; }
T pick(double) { return T{2}; }
int main() {
    S &r = pick(1.5);
    return r.v;
}
