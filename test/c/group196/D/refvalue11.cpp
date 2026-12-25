bool cb(const bool &b) { return b; } bool vb(bool b) { return b; } char ar[3]; int x;
int f() { return cb(ar); }
int g() { return vb(ar); }
int h() { return cb(&x); }
int k() { const bool &r = ar; return r; }
