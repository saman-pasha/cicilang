// GNU's compound literal of an aggregate with a destructor is a temporary in C++
extern "C" int printf(const char *, ...);
struct Q { int id; ~Q() { printf("~%d ", id); id = -1; } }; struct S { Q q; int n; }; int f(Q q) { return q.id; } int r(const S &s) { return s.q.id + s.n; }
Q g = (Q){40}; S gs = (S){{41}, 1};
int main() {
  printf("%d|\n", f((Q){5})); printf("%d|\n", (Q){6}.id); printf("%d|\n", r((S){{7}, 8})); printf("%d|\n", r((S){Q{9}, 10})); printf("%d|\n", ((S){{7}, 8}).n);
  Q a = (Q){11}; const Q &b = (Q){12}; S s = (S){{13}, 14}; Q *p = new Q((Q){15}); delete p; printf("%d %d %d|\n", a.id, b.id, s.n); a = (Q){16}; printf("%d|\n", a.id);
}
