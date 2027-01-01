extern "C" int printf(const char *, ...);
struct S { char a[3]; };
S t = { { "ab" } };
S u[2] = { { "cd" }, { { "ef" } } };
int x = 1, arr[4];
int d = &x - &x;
int y = (int)(long)&x;
long z = (long)&x;
int e = &arr[3] - arr;
bool b = &x == &arr[0];
int main() { static int q = (int)(long)&x; S k = { { "gh" } }; printf("%s %s %s %d %d %d %d %d %s\n", t.a, u[0].a, u[1].a, d, y == (int)(long)&x, z == (long)&x, e, b + (q == y), k.a); return 0; }
