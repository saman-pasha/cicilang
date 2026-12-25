enum E { A = 1u << 31, B = A >> 3, C = A << 1, D = A * 4, F = A == 2147483648u, G = A > 0, H = -A, I = A + A, J = ~A, K = A ? 5 : 6, L = A / 2, M = A % 7 };
enum E2 { A2 = 0x100000000, B2 = A2 << 4, C2 = A2 * 2, D2 = A2 >> 33, E2x = sizeof A2, F2 = (int)A2, G2 = A2 / 0x10000000 };
long long v[] = { A, B, C, D, F, G, H, I, J, K, L, M, A2, B2, C2, D2, E2x, F2, G2 };
enum E3 { A3 = -5, B3 = A3 >> 1, C3 = 4294967295, D3 = C3 + 1, E3x = C3 == -1 };
extern int printf(const char *, ...);
int main(void) { for (int i = 0; i < 19; i++) printf("%lld ", v[i]); printf("%lld %lld %lld\n", (long long)C3, (long long)D3, (long long)E3x); return 0; }
