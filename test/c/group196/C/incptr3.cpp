void ti(int *); void ts(struct S *); struct S { int a; }; class K2; void tk(K2 *);
int main() { void *v = 0; const void *cv = 0; ti(v); ts(v); ti(cv); K2 *k = 0; ti(k); S *s = 0; tk(s); int *ip = 0; tk(ip); double *d = 0; ti(d); const int *ci = 0; ti(ci); }
