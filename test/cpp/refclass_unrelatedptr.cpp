struct S { int v; };
struct V { S s; };
int main() {
    V v{{7}};
    V *p = &v;
    S &r = *p;
    return r.v;
}
