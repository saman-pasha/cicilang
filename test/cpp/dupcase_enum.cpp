enum E { A, B };
int f(E e) { switch (e) { case A: return 1; case A: return 2; default: return 0; } }
int main() { return f(B); }
