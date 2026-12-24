struct S { int v; int operator()() const { return v; } S operator+(S o) const { return S{v + o.v}; } };
constexpr S s{3};
constexpr S a8 = s + s;
