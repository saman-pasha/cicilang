struct R { int &r; int v; };
int main() {
    int z = 1;
    R rr{z, 2};
    const auto &[q, v] = rr;
    v = 3;
    return q;
}
