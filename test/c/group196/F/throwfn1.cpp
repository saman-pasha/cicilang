extern "C" int printf(const char *, ...);
int f(int x) { return x + 1; } struct S { static int st(int x) { return x * 2; } };
int t(int k) { try { if (k == 0) throw f; if (k == 1) throw &f; if (k == 2) throw S::st; int (&r)(int) = f; throw r; } catch (int (*p)(int)) { return p(k + 10); } catch (...) { return -1; } }
int main() { printf("%d %d %d %d\n", t(0), t(1), t(2), t(3)); }
