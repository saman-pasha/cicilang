struct S { int v; };
struct T { int w; };
int main() {
    S &r = T();
    return r.v;
}
