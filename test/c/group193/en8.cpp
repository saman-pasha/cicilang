enum E { A }; int f(int k) { enum E { B, C }; E e = B; switch (e) { case B: return 1; } return 0; }
int main() { return f(1); }
