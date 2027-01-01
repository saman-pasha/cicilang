namespace a { struct S {}; } namespace d { int h(const a::S &); }
namespace z { int q(int); int r() { a::S s; return h(s); } }
namespace a { using d::h; }
namespace z { int r2() { a::S s; return h(s); } }
