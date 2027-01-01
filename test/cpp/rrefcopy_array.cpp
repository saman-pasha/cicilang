struct A3 { int x; int &&rr; };
struct H { A3 a[1]; int y; };
int main() {
    int v = 1;
    H h{{{2, static_cast<int &&>(v)}}, 3};
    H g = h;
    return g.y;
}
