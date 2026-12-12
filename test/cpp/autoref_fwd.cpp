struct P { int a; int b; };
int main() {
    const P cp{3, 4};
    const P *pp = &cp;
    const int carr[2] = {1, 2};
    auto &&j = cp.a; j = 1; return j + pp->a + carr[0];
}
