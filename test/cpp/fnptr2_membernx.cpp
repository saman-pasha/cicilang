struct A { void take(void (*f)() noexcept) {} };
void g() {}
int main() { A a; a.take(g); return 0; }
