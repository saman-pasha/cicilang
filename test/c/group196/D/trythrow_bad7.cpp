struct X { int k; X(int a) : k(a) {} ~X() noexcept(false) { if (k > 3) throw k; } };
int f(int k) { X *x = new X(k); int *p = nullptr; try { p = new int(1); delete x; delete p; } catch (int e) { return e; } return 0; }
int main() { return f(9); }
