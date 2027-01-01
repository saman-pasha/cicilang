struct P { int a; int b; };
struct Q { P p; int arr[2]; };
int main() {
    const P cp{3, 4};
    const Q cq{{5, 6}, {7, 8}};
    auto &e = cq.arr[1]; e = 5; return e + cp.a;
}
