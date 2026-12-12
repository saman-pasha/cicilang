struct A3 { int x; int &&rr; };
A3 g(A3 &m) {
    A3 o = m;
    return o;
}
int main() { int v = 1; A3 m{2, static_cast<int &&>(v)}; return g(m).x - 2; }
