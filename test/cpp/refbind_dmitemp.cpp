struct A2 {
    int x;
    int &&rr = 6;
    A2() : x(1) {}
};
int main() { A2 a; return a.x - 1; }
