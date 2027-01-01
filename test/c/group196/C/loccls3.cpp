int n = 1; struct S { int m = 1; struct In { int k; int g() { return m; } }; };
struct S2 { int n = 1; struct In { int g() { return n + 1; } int u() { return sizeof(n); } }; };
struct S3 { int q() { return 1; } static int s() { return 2; } struct In { int c() { return s() + q(); } }; };
struct B { int bm; int bf() { return 1; } };
struct D : B { struct In { int g() { return bm; } }; };
struct D2 : B { struct In { int g() { return bf(); } }; };
namespace w { struct T { int z; struct P { struct I { int g() { return z; } }; }; }; }
struct S5 { int m; struct In { int g(); }; }; int S5::In::g() { return m; }
int main() { return 0; }
