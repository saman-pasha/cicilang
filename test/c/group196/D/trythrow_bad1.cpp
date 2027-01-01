void work(int *p) { if (*p > 2) throw *p; }
int f(int k) { int *p = nullptr; try { p = new int(k); work(p); delete p; } catch (int e) { return e; } return 0; }
int main() { return f(1); }
