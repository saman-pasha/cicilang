struct S { int v; };
struct D : S { int w; };
struct F { D mk() { D d; d.v = 1; d.w = 2; return d; } };
int main() {
    F f;
    S &r = f.mk();
    return r.v;
}
