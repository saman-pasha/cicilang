void g(); void (&r)() = g;
int main() { static_assert(noexcept(r())); return 0; }
