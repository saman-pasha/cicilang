extern "C" int printf(const char *, ...);
struct S { int x; S(int a) : x(a) {} };
struct B { S s{1}; virtual S *operator->() { return &s; } virtual const S *operator->() const { static const S c{5}; return &c; } virtual ~B() {} };
struct D : B { S t{2}; S *operator->() override { return &t; } };
struct E : D { S u{3}; S *operator->() override { return &u; } const S *operator->() const override { static const S c{6}; return &c; } };
int main() { B b; D d; E e; B *p[] = { &b, &d, &e }; for (B *q : p) { B &r = *q; const B &k = r; printf("%d %d\n", r->x, k->x); } return 0; }
