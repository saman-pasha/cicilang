extern "C" { char *strdup(const char *); } struct Q { char *s = nullptr; void *v = nullptr; int n; }; void rs(char *&r) { r = strdup("x"); }
Q m2() { Q l; rs(l.s); return l; }
int main() { Q a = m2(); return a.n; }
