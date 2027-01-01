#include <cstdio>
enum class S : unsigned { a = 0xffffffff, b = a - 1, c = a + 1 };
enum T : unsigned char { t1 = 255, t2 = t1 - 254, t3 = (unsigned char)(t1 + 1), t4 = t1 / 5 };
enum class U : short { u1 = -5, u2 = u1 * 2, u3 = u1 < 0, u4 = -u1 };
enum class V : unsigned long long { v1 = ~0ull, v2 = v1 >> 60, v3 = v1 + 2 };
int main() { std::printf("%u %u %d %d %d %d %d %d %llu %llu\n", (unsigned)S::b, (unsigned)S::c, t2, t3, t4, (int)U::u2, (int)U::u3, (int)U::u4, (unsigned long long)V::v2, (unsigned long long)V::v3); return 0; }
