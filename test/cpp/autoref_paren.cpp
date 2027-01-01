struct P { int a; int b; };
struct Q { P p; int arr[2]; };
int main() {
    const P cp{3, 4};
    const Q cq{{5, 6}, {7, 8}};
    auto &pc = (cp.a); pc = 5; return pc + cq.p.a;
}
