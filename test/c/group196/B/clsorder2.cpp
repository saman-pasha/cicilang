/* ... on one line (1.6.196) */
struct Q { int m = 2.5; static constexpr signed char k = 301; };
signed char a = 300; struct Q1 { int m = 2.5; static constexpr signed char k = 301; }; signed char b = 303;
int main() { Q q; Q1 r; return q.m + r.m; }
