extern "C" int printf(const char *, ...);
int main() { enum E : unsigned char { A = 1 }; int s1 = sizeof(E); { enum E : long long { B = 1 }; printf("%d %d\n", s1, (int)sizeof(E)); E e = B; printf("%d\n", (int)sizeof e); } printf("%d\n", (int)sizeof(E)); }
