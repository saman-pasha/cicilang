extern "C" int printf(const char *, ...);
struct S { S *self; int k; S(int k) : self(this), k(k) {} S(const S &o) : self(this), k(o.k + 100) {} ~S() { printf("~%d ", k); } };
int main(int c, char **) { S h = c ? S(8) : S(9); printf("%d %d\n", h.self == &h, h.k); }
