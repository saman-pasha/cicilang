// a temporary of static storage, destroyed after main
extern "C" int printf(const char *, ...);
struct S { int a; S(int x) : a(x) { printf("c%d ", x); } ~S() { printf("d%d ", a); } }; S mk(int k) { return S(k); } int h() { return 7; } int v = 3; int &hr() { return v; } int arr[3] = {1, 2, 3}; int (&ha())[3] { return arr; }
const S &r = mk(5); const int &q = h(); int &&rr = h(); int &w = hr(); int (&ra)[3] = ha(); auto &aw = hr(); const auto &ca = mk(6); S &&x = S(8);
int main() { rr++; w = 9; ra[1] = 8; aw++; printf("| %d %d %d %d %d %d %d |", r.a, q, rr, v, arr[1], ca.a, x.a); }
