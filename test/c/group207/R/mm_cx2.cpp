static int d[3]; static int g; static const int h[2] = { 4, 5 };
constexpr int cc[2] = { 6, 7 };
constexpr const int *p = d;
constexpr const int *q = &g;
constexpr const int *r = h;
constexpr const int *s = cc;
constexpr int e = p[1];
constexpr int f = *q;
constexpr int i = *p;
constexpr int k = s[1] + 0;
constexpr int m = *s;
int main() { return 0; }
