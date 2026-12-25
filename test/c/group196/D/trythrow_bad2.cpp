void work(int k) { if (k > 2) throw k; }
int f(int k) { int *p = nullptr; try { p = new int(k); delete p; work(k); } catch (int e) { delete p; return e; } return 0; }
int main() { return f(1); }
