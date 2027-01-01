extern "C" int printf(const char *, ...);
struct Q { int id; ~Q() { printf("~%d ", id); } }; struct S1 { Q q; int n; }; struct S2 { Q q[2]; int n; }; struct S3 { Q q[2]; int n; ~S3() { printf("~S3 "); } };
int f1(S1 s) { return s.q.id + s.n; } int f2(S2 s) { return s.q[1].id + s.n; } int f3(S3 s) { return s.q[1].id + s.n; } int r2(const S2 &s) { return s.n; } int f0(Q q) { return q.id; }
int main() { printf("%d\n", f1(S1{1, 2})); printf("%d\n", f1({3, 4})); printf("%d\n", f2(S2{{{1}, {2}}, 3})); printf("%d\n", f2({{{1}, {2}}, 3})); printf("%d\n", f3(S3{{{1}, {2}}, 3})); printf("%d\n", r2(S2{{{1}, {2}}, 3})); printf("%d\n", r2({{{1}, {2}}, 3})); printf("%d\n", f0(Q{5})); printf("%d\n", f0({6})); S2{{{1}, {2}}, 3}; printf("|\n"); }
