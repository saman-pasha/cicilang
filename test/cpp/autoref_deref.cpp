struct P { int a; int b; };
int main() {
    const P cp{3, 4};
    const P *pp = &cp;
    const int carr[2] = {1, 2};
    auto &g = *pp; g.a = 1; return cp.a + carr[0];
}
