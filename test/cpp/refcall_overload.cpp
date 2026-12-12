struct S { int v; };
S gs = {7};
S &pick(int) { return gs; }
S pick(double) { S t = {2}; return t; }
int main() {
    S &r = pick(1.5);
    return r.v;
}
