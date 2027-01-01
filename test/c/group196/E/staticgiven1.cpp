// the statics of a local class's function named in its initializers: their addresses, an array and a plain pointer's value (1.6.219)
int f() { static int s = 4; static int arr[3] = {5, 6, 7}; static int *sp = arr; struct L { int *q = &s; int *r = arr; int *t = sp; const int *u = &arr[1]; int *w; L() : w(arr + 1) {} }; L l; return *l.q + l.r[0] + l.t[2] + *l.u + *l.w; } int main() { return f(); }
