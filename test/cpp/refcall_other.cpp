struct S { int v; };
struct T { int w; };
struct F { T t() { return T{4}; } };
int main() {
    F f;
    S &r = f.t();
    return r.v;
}
