// two arrays compared (1.6.218): a conditional of two arrays of one type is an array still, of two types a pointer, of which clang++ says nothing
int a[3], b[4], d[3];
struct s { int m[3]; } g;
bool f1(bool c) { return (c ? a : d) == a; }
bool f2(bool c) { return (c ? a : b) == d; }
bool f3(bool c) { return (c ? a : b) == (c ? d : b); }
bool f4() { return g.m == a; }
bool f5(int (&r)[3]) { return r != d; }
