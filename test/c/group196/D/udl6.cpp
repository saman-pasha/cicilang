constexpr int operator""_s(const char *s, unsigned long n) { return (int)n; }
#define _s "x"
int main() { const char *p = "ab" _s; return p[2] != 'x'; }
