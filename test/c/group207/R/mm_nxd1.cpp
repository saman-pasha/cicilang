void g() noexcept; void g(int);
int main() { static_assert(noexcept(g(1))); return 0; }
