// A LAMBDA THAT NAMES SUCH A MEMBER IN AN UNEVALUATED OPERAND ALONE (1.6.219)
// AN ENCLOSING LOCAL THAT A LAMBDA NAMES IN UNEVALUATED OPERANDS ALONE (1.6.132; [basic.def.odr]/2, [expr.prim.lambda.capture]/7):
// with no capture, `sizeof(x)', `decltype(x)', `alignof(d)', `noexcept(x)', an operand that is an expression over the name, a
// parenthesized name, whose decltype is a reference, an array's size, a class object's member and a block's anonymous union's
// member. They were `use of undeclared identifier 'x'' and `not lowered yet: decltype_unknown'
extern "C" int printf(const char *, ...); namespace std { using ::printf; }
struct S { char c; double m; int f() noexcept { return 1; } int g() { return 2; } };
int main() {
    int x = 3;
    double d = 1.5;
    short arr[5] = { 1, 2, 3, 4, 5 };
    S s = { 'a', 2.5 };
    union { int i; unsigned char b[4]; };
    i = 9;
    auto sizes = [] { return (int)sizeof(x) + (int)sizeof(d) * 10 + (int)sizeof(arr) * 100; };
    auto typed = [] { decltype(x) y = 4; decltype(d) z = 0.25; return y + (int)(z * 8); };
    auto aligned = [] { return (int)alignof(decltype(d)) + (int)sizeof(x + 1L); };
    auto quiet = [] { return (noexcept(s.f()) ? 1 : 0) + (noexcept(s.g()) ? 10 : 0) + (noexcept(x + 1) ? 100 : 0); };
    auto member = [] { return (int)sizeof(s.m) + (int)sizeof(s) * 10; };
    auto byref = [](int &r) { decltype((x)) q = r; q += 5; return q; };
    auto anon = [] { return (int)sizeof(i) + (int)sizeof(b) * 10; };
    auto mixed = [x] { return x + (int)sizeof(d); };
    auto init = [x = 2.5, d = 'c'] { return (int)sizeof(x) * 10 + (int)sizeof(d); };
    const int kc = 7;
    auto cst = [] { return kc + (int)sizeof(kc); };
    int v = 20;
    std::printf("%d %d %d %d %d\n", sizes(), typed(), aligned(), quiet(), member());
    std::printf("%d %d %d %d %d %d %d\n", byref(v), v, anon(), mixed(), init(), cst(), x + (int)d + arr[4] + i);
    return 0;
}
