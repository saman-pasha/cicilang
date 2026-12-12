struct S { int v; };
struct D : S { int w; };
S gs{7};
S &pick(int) { return gs; }
D pick(double) { D d; d.v = 1; d.w = 2; return d; }
int main() {
    S &r = pick(1.5);
    return r.v;
}
