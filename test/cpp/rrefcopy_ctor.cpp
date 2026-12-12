struct A3 {
    int x = 2;
    int &&rr;
    A3(int &&a) : rr(static_cast<int &&>(a)) {}
};
int main() {
    int v = 8;
    A3 m(static_cast<int &&>(v));
    A3 o(m);
    return o.x;
}
