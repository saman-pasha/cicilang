struct C { C(); C(const char *); C operator+(const C &) const; C operator-() const; int operator[](C *) const; C &operator+=(const C &); C operator*(int) const = delete; bool operator<(const C &) const; };
struct D { D(); int a; };
C operator-(C, C);
C operator/(const C &, D &);
C operator/(const C &, int *);
D operator++(D &);
bool operator==(const D &, const D &);
void f(C c, D d, const C cc) {
    c + 1;
    c - 1;
    1 - c;
    c / 1;
    c / D();
    -d;
    d - d;
    c[1];
    c += 1;
    cc += c;
    c < 1;
    1 < c;
    d == 1;
}
void g(C c, D d, const D cd) {
    ++c;
    d++;
    ++cd;
    c + d;
    d + c;
    c % c;
    ~c;
    c << 1;
    d = 1;
    c && d;
    d || 1;
    c ? 1 : 2;
    for (; c;) {}
    do {} while (d);
    d = c;
}
