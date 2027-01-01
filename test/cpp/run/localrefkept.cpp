// WHAT THE RULE OF A LOCAL REFERENCE'S INITIALIZER KEEPS (1.6.132; [dcl.init.ref]/5): a non-const lvalue reference bound to an
// lvalue of its type -- a name, in parentheses and in braces, a member, an element, a dereference, a conditional of two
// lvalues, a prefix step, an assignment, a comma, a call that gives a reference, a cast to a reference --, a derived class's
// object for its base's reference, an array's and a pointer's reference, a volatile one, a deduced one, and a const or an
// rvalue reference bound to a temporary; an rvalue reference bound to an xvalue, to an lvalue of another type and to a
// function; a namespace's references, a deduced one among them; and a reference bound through a temporary's member call, whose
// temporary is destroyed once
#include <cstdio>
struct Base { int b; };
struct Derived : Base { int d; };
struct S { int m; int arr[3]; };
enum E { e0, e1 };
static int g = 40;
static int &fref() { return g; }
static int gx = 3;
int &gr = gx;
auto &ga = gx;
const auto &gc = 5;
const int &gk = 7;
int &&gm = 8;
static int twice(int v) { return v + v; }
static int drops;
struct Tmp { int k; Tmp(int k) : k(k) {} ~Tmp() { drops++; } int &pick() { return k > 0 ? g : gx; } };
int main() {
    int x = 1, y = 2;
    const int ci = 9;
    int *p = &y;
    S s = { 5, { 6, 7, 8 } };
    Derived dv; dv.b = 11; dv.d = 12;
    E en = e1;
    int a3[3] = { 1, 2, 3 };
    int &a(x);
    int &b{x};
    int &c = x;
    int &pc = (x);
    const int &d = 4;
    int &&e = 5;
    const double &cd = x;
    int &m = s.m;
    int &el = s.arr[1];
    int &dr = *p;
    int &cn = x < y ? x : y;
    int &pre = ++y;
    int &as = (y = 30);
    int &cm = ((void)x, y);
    auto &au = x;
    const auto &ca = 5;
    int &fr = fref();
    Base &br = dv;
    const int &cr = ci;
    int (&ar)[3] = a3;
    int *&pr = p;
    volatile int &vr = x;
    S &sr = s;
    E &er = en;
    int &sc = static_cast<int &>(x);
    const int &sum = x + y;
    int &&mv = static_cast<int &&>(x);
    double &&other = x;
    int (&&fr2)(int) = twice;
    a += 1; b += 1; c += 1; pc += 1; m += 1; el += 1; dr += 1; cn += 1; pre += 1; as += 1; cm += 1; au += 1; fr += 1;
    br.b += 1; ar[2] += 1; *pr += 1; vr += 1; sr.arr[0] += 1; er = e0; sc += 1; e += 1;
    std::printf("%d %d %d %d %.1f %d %d %d\n", x, y, d, e, cd, s.m, s.arr[0], s.arr[1]);
    std::printf("%d %d %d %d %d %d %d %d\n", g, dv.b, cr, a3[2], *p, (int)en, ca, sum);
    gr += 1; ga += 1; gm += 1; mv += 1; other += 0.5;
    std::printf("%d %d %d %d %d %.1f %d\n", gx, gc, gk, gm, x, other, fr2(4));
    int &tp = Tmp(1).pick();
    int &tq = Tmp(0).pick();
    tp += 100; tq += 100;
    std::printf("%d %d %d\n", g, gx, drops);
    return 0;
}
