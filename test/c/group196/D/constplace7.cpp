struct C { int z; int y[2]; };
int f(const C &r, bool b) { int x = 0; int *q = b ? &r.z : nullptr; int *q2 = b ? &x : &r.z; const int *q3 = b ? &x : &r.z; int &a = b ? x : x; return a; }
int main() { return 0; }
