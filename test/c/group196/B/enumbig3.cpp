extern "C" int printf(const char *, ...);
enum E { A = 1u << 31, B = A >> 3, C = A << 1, D = A * 4, F = A == 2147483648u, G = A > 0, H = -A, I = A + A, J = ~A, K = A ? 5 : 6, L = A / 2, M = A % 7 };
enum class S : unsigned { a = 0xffffffff, b = a - 1, c = a + 1 };
long long v[] = { A, B, C, D, F, G, H, I, J, K, L, M };
int main() { for (long long x : v) printf("%lld ", x); printf("%u %u\n", (unsigned)S::b, (unsigned)S::c); return 0; }
