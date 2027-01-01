namespace c { struct U {}; U u; } namespace a { namespace d { int h2(const c::U &); int h2(int, int); } }
struct K { int run() { return a::h2(c::u); } };
int main() { return 0; }
