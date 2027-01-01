struct R2 { const int &c; int v; };
int f(R2 *p, R2 &q) {
    int z = 1;
    R2 a[2] = {{z, 1}, {z, 2}};
    p->c = 5;
    return a[0].v + q.v;
}
int main() { return 0; }
