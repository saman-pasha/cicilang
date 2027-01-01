struct P { int a; int b; };
struct Q { P p; int arr[2]; };
int main() {
    const P cp{3, 4};
    const Q cq{{5, 6}, {7, 8}};
    auto &d = cq.p.b; d = 5; return d + cp.a;
}
