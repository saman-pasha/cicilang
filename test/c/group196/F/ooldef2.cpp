struct C { int a; bool operator==(const C &) const; };
bool C::operator==(const C &) const = default;
struct D { int a; friend bool operator==(const D &, const D &); };
bool operator==(const D &, const D &) = default;
struct S { S &operator=(const S &); int k; };
S &S::operator=(const S &) = default;

namespace q { struct T { T(); ~T(); int x = 3; }; }
q::T::T() = default;
q::T::~T() = default;
struct U { inline U(); int x = 3; };
inline U::U() = default;
int main() { C a{1}, b{1}, c{2}; D x{1}, y{2}; S s, t; s.k = 4; t = s; return !(a == b) + (a == c) + (x == y) + !(x == x) + t.k - 4 + q::T().x - 3 + U().x - 3; }
