// globals of classes with no constructor
extern "C" int printf(const char *, ...);
struct S { int a; ~S() { printf("d%d ", a); } }; S mk(int k) { return S{k}; } int h() { return 5; } struct H { S s; int k; }; H mh() { return {{8}, 9}; }
S g1{h()}; S g2 = mk(3); H g3 = {{h() + 1}, h()}; H g4 = mh(); S g5; S g6 = {4}; const S &r1 = mk(7); const H &r2 = H{{9}, 2}; namespace n { S g7 = mk(10); } S ga[2] = {{h()}, mk(12)}; S &&r3 = S{h() + 20};
int main() { printf("%d %d %d %d %d %d %d %d %d %d %d | ", g1.a, g2.a, g3.k, g4.k, g5.a, g6.a, r1.a, r2.s.a, n::g7.a, ga[0].a + ga[1].a, r3.a); }
