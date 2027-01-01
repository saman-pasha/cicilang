namespace c { struct U {}; U u; } namespace d { template <class Q> int h2(Q); }
int main() { return ::c::h2(&c::u); }
