// static locals of classes with no constructor
extern "C" int printf(const char *, ...);
struct S { int a; ~S() { printf("d%d ", a); } }; S mk(int k) { return S{k}; } struct N { ~N() { printf("~N "); } }; struct H { S s; int k; }; int h() { return 5; } H mh() { return {{8}, 9}; }
int f() { static S a = mk(4); static S b = {5}; static S c{h()}; static N n; static H e = {{6}, 7}; static H g = mh(); static S i; return a.a + b.a + c.a + e.k + g.k + i.a; }
int main() { printf("%d ", f()); printf("%d | ", f()); }
