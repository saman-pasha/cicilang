extern "C" int printf(const char *, ...);
struct Q { int id; ~Q() { printf("~%d ", id); } }; Q g[2] = {5, 6}; struct R { Q q; int n; }; R r = {1, 2}; R rs[2] = {1, 2, 3, 4};
int main() { R l{1, 2}; R m[2]{1, 2, 3}; printf("%d %d %d %d %d %d\n", g[1].id, r.n, rs[1].q.id, l.n, m[1].q.id, m[1].n); }
