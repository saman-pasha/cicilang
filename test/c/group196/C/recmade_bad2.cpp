extern "C" { int posix_memalign(void **, __SIZE_TYPE__, __SIZE_TYPE__); } struct Q { char *s = nullptr; void *v = nullptr; int n; };
Q m3() { Q l; posix_memalign(&l.v, 16, 100); return l; }
int main() { Q a = m3(); return a.n; }
