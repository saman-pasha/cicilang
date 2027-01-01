// 1.6.214: a record that its function makes part by part of static values, returned
struct P { int *p = nullptr; int n = 0; }; P mk() { P l; return l; } P mk2(int k) { P l; l.n = k; return l; } struct Q { const char *s = "x"; int *q = nullptr; P in; }; Q mq() { Q l; l.in.n = 4; return l; }
int main() { P a = mk(); P b = mk2(3); Q c = mq(); return a.n + b.n - 3 + c.in.n - 4 + (c.s[0] != 'x'); }
