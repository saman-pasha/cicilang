struct A3 { int x; int &&rr; };
int take(A3 a) { return a.x; }
int main() {
    int v = 1;
    A3 m{2, static_cast<int &&>(v)};
    return take(m);
}
