typedef void F(); F g;
int main() { static_assert(noexcept(g())); return 0; }
