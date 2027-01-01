namespace c { struct U {}; U u; } namespace d { int h2(int); int h2(c::U *); }
int main() { return ::c::h2(1); }
