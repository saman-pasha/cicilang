extern "C" int printf(const char *, ...);
struct S { long self; int k; S(int k) : self((long) this), k(k) { printf("+%d ", k); } S(const S &o) : self((long) this), k(o.k + 100) { printf("c%d ", k); } ~S() { printf("~%d ", k); } };
int main() { S n = (0, S(16)); printf("| "); S m = (S(15), S(17)); printf("%d%d\n", n.self == (long) &n, m.self == (long) &m); }
