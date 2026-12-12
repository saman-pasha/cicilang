struct A2 {
    int x;
    const int &c = 5;
    A2(int v)
        : x(v) {}
};
int main() { A2 a(1); return a.x - 1; }
