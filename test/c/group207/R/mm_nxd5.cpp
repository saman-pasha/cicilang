struct M { M() noexcept(false); }; struct T { M m; };
int main() { static_assert(noexcept(T())); return 0; }
