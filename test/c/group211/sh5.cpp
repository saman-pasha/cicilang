struct R { int k; }; R r; int t = 9;
int main() { enum { t = 5, u = t + r.k }; return u; }
