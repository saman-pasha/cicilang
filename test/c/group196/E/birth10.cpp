// an aggregate's temporary that a global is
extern "C" int printf(const char *, ...);
struct S { int a; ~S() { printf("d%d ", a); } }; int h() { return 5; } S mk(int k) { return S{k}; }
S g9 = S{h() + 1}; S g8 = S{7}; S g7(S{8}); S &&r3 = S{h() + 20}; const S &r4 = S{9}; S ga[3] = {S{h() + 30}, mk(41), S{42}}; namespace n { S g6 = S{h() + 50}; } S g5{S{h() + 60}};
struct T { static S s; }; S T::s = S{h() + 70};
int main() { static S l = S{h() + 80}; printf("%d %d %d %d %d %d %d %d %d %d %d | ", g9.a, g8.a, g7.a, r3.a, r4.a, ga[0].a, ga[2].a, n::g6.a, g5.a, T::s.a, l.a); }
