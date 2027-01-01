struct S { int v; };
struct T { S s; operator S() const { return s; } };
int main() {
    T t{{3}};
    S &r = t;
    return r.v;
}
