template <class... A> bool r(A... a) { (a && ...); return true; } template <class... A> void t(A... a) { (a.g() + ... + 0); } template <class... A> void u(A... a) { (a, ...); }
struct S { void f() {} int g() { return 1; } };
int main() { r(true); t(); t(S()); u(); u(1); u(1, 2); r(true, false); }
