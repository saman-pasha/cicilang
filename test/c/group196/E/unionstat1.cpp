extern "C" int printf(const char *, ...);
struct C { static int sv; static int arr[2]; }; union U { static int sv; int k; }; int C::sv = 1; int C::arr[2] = {1, 2}; int U::sv = 3;
int main() { auto &q = C::arr; q[1]++; auto *p = C::arr; p++; int &u = U::sv; u++; auto &x = U::sv; x++; for (int &z : C::arr) z++; printf("%d %d %d\n", *p, U::sv, C::arr[0]); }
