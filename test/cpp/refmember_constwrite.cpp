struct R2 { const int &c; int v; };
int main() {
    int z = 1;
    R2 r{z, 2};
    r.c = 5;
    return r.v;
}
