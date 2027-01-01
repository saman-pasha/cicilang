void g();
int main() { static_assert(noexcept((g)())); return 0; }
