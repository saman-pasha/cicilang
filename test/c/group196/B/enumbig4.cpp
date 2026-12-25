extern "C" int printf(const char *, ...);
constexpr unsigned f() { return 1u << 31; }
enum E { A = f(), B = A << 1, H = -A, D = A * 2 };
enum G { P = 1u << 31, Q = P << f() / 2147483647u, R = P + P };
int g() { enum { X = 1u << 31, Y = X + X, Z = -X }; return (Y == 0) + (Z == X); }
int main() { printf("%lld %lld %lld %lld %lld %lld %lld %d\n", (long long)A, (long long)B, (long long)H, (long long)D, (long long)P, (long long)Q, (long long)R, g()); return 0; }
