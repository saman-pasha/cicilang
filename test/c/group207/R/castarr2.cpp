extern "C" int printf(const char *, ...);
struct B { int b[3] = {1, 2, 3}; const int (&cv() const volatile)[3] { return const_cast<const int (&)[3]>(b); } };
int main() {
    B x; const int (&r)[3] = x.cv(); volatile int m[2][2] = {{1, 2}, {3, 4}}; int (&z)[2][2] = const_cast<int (&)[2][2]>(m);
    int *const p = m[0] ? &z[1][1] : 0; printf("%d %d %d\n", r[1], z[1][0], *const_cast<int *&>(p));
}
