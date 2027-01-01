namespace c { struct U {}; U u; } namespace a { namespace d { int h2(const c::U &); } }
namespace a { struct K { int run() { return h2(c::u); } }; }
int main() { return 0; }
