extern "C" int printf(const char *, ...); struct Circle { double r; }; struct Rect { double w, h; };
struct S { int tag; double v; S(Circle x) : tag(0), v(x.r) {} S(Rect x) : tag(1), v(x.w * x.h) {} };
int main() { S s[] = {Circle{1}, Rect{2, 3}}; S t[2] = {Rect{4, 5}, Circle{7}}; S u = Rect{1, 2}; printf("%d %g %d %g %g %g %g\n", s[0].tag, s[0].v, s[1].tag, s[1].v, t[0].v, t[1].v, u.v); }
