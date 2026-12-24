struct Ag2 { int m; int k; }; struct Hd { Ag2 a; int z; Hd(const Ag2 &x) : a(x), z(1) {} };
int main() { Ag2 a{6, 1}; Hd q(a); Hd r = q; Hd s(q); return r.a.m + s.a.m - 12; }
