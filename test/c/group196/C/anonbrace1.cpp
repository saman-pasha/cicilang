// 1.6.214: an anonymous struct's own braces in a list of a class, whose members are the class's
extern "C" int printf(const char *, ...);
struct V { int t; struct { int c = 7; int d; }; int e = 3; int sum() const { return t + c * 10 + d * 100 + e * 1000; } };
struct W { int t; struct { int c, d; }; int e; int sum() const { return t + c * 10 + d * 100 + e * 1000; } };
V gv{1, {2}, 4}; V gw{1, {}, 4}; V gx{1}; W gy{1, {2}, 4}; W gz{1, {}, 4}; W ga{1, 2, 3, 4}; 
int main() { V v{1, {2}, 4}, w{1, {}, 4}, x{1}, z{1, {}}; W y{1, {2}, 4}, u{1, {}, 4}, a{1, 2, 3, 4}; V q{1, 5, 6, 7};
  printf("%d %d %d %d %d %d\n", gv.sum(), gw.sum(), gx.sum(), gy.sum(), gz.sum(), ga.sum()); printf("%d %d %d %d %d %d %d %d\n", v.sum(), w.sum(), x.sum(), z.sum(), y.sum(), u.sum(), a.sum(), q.sum()); }
